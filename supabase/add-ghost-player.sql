-- Adds the ghost player (one player who switches teams partway through a round).
-- Existing events, players and scores are untouched.
-- Paste into Supabase → SQL Editor → New query → Run. Safe to run more than once.
alter table event_players
  add column if not exists switch_team_id uuid references event_teams(id) on delete set null,
  add column if not exists switch_after smallint check (switch_after between 1 and 17);

-- only one ghost player per event
create unique index if not exists one_ghost_per_event on event_players (event_id) where switch_team_id is not null;

-- Make the new columns visible to the app straight away.
notify pgrst, 'reload schema';
