-- Adds a GHIN number to saved players. Existing players and scores are untouched.
-- Paste into Supabase → SQL Editor → New query → Run. Safe to run more than once.
alter table players
  add column if not exists ghin text check (ghin ~ '^[0-9]{1,10}$');

-- Make the new column visible to the app straight away.
notify pgrst, 'reload schema';
