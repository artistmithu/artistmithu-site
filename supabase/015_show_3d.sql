-- 015: a show can be opened as a 3D gallery. When "৩ডি" is ticked for a show in the studio panel,
-- the site builds /shows/<slug>/3d/ from that show's chosen works (in their order), and /3d/ shows the newest such show.
-- intro_3d_title / intro_3d_text: the words on the opening screen of the 3D gallery (empty = the show's name).
-- Run once in the Supabase SQL editor. Adds three columns; nothing is deleted or changed.
alter table public.exhibitions
  add column if not exists show_3d boolean not null default false,
  add column if not exists intro_3d_title text,
  add column if not exists intro_3d_text text;
