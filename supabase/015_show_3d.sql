-- 015: a show can be opened as a 3D gallery. When "৩ডি" is ticked for a show in the studio panel,
-- the site builds /shows/<slug>/3d/ from that show's chosen works (in their order), and /3d/ shows the newest such show.
-- Run once in the Supabase SQL editor. Adds one column; nothing is deleted or changed.
alter table public.exhibitions add column if not exists show_3d boolean not null default false;
