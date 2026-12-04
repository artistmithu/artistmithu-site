-- 014: visitor counter. Counts page views and visitors per day and per page, shown in the site footer
-- ("এ পর্যন্ত N জন দর্শক · M বার দেখা হয়েছে") and in the studio panel's "ভিজিটর" tab.
-- Privacy: no IP address, cookie id or browser details is stored, only daily totals per page.
-- A "visitor" is a browser the site has not seen before (a flag in that browser's localStorage).
-- Run once in the Supabase SQL editor. No drop statements on data.

create table if not exists public.page_views (
  day date not null default (now() at time zone 'Asia/Dhaka')::date,
  path text not null check (length(path) between 1 and 200),
  views bigint not null default 0,
  visitors bigint not null default 0,  -- first-ever visits that landed on this page that day
  primary key (day, path)
);
create index if not exists page_views_path_idx on public.page_views (path);

alter table public.page_views enable row level security;
drop policy if exists "admin read page views" on public.page_views;
create policy "admin read page views" on public.page_views for select using (public.is_admin());
-- No insert/update policy: the public only writes through count_view() below.

-- Called by every public page once it loads. Adds one view (and one visitor when p_new) and returns the running totals.
create or replace function public.count_view(p_path text, p_new boolean default false)
returns json language plpgsql volatile security definer set search_path = public as $$
declare
  p text := left(coalesce(nullif(split_part(split_part(p_path, '?', 1), '#', 1), ''), '/'), 200);
begin
  if p !~ '^/' then p := '/'; end if;
  insert into page_views as v (day, path, views, visitors)
  values ((now() at time zone 'Asia/Dhaka')::date, p, 1, case when p_new then 1 else 0 end)
  on conflict (day, path) do update set views = v.views + 1, visitors = v.visitors + excluded.visitors;
  return json_build_object(
    'views', (select coalesce(sum(views), 0) from page_views),
    'visitors', (select coalesce(sum(visitors), 0) from page_views),
    'page', (select coalesce(sum(views), 0) from page_views where path = p),
    'today', (select coalesce(sum(views), 0) from page_views where day = (now() at time zone 'Asia/Dhaka')::date)
  );
end $$;
revoke all on function public.count_view(text, boolean) from public;
grant execute on function public.count_view(text, boolean) to anon, authenticated;
