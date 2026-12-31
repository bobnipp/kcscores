-- Adds the ghost player (one player who moves between teams during a round).
-- Replaces the first version of this file, which allowed one switch only: run this one whether or not you ran that.
-- Events, players and scores are untouched; a ghost saved by the first version is carried over.
-- Paste into Supabase → SQL Editor → New query → Run. Safe to run more than once.

-- [{"team_id": "...", "after": 6}, ...] in hole order; null for everyone but the ghost
alter table event_players
  add column if not exists ghost_switches jsonb check (jsonb_typeof(ghost_switches) = 'array');

-- Carry over and remove the first version's columns, if they are there.
do $$
begin
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'event_players' and column_name = 'switch_team_id') then
    execute 'update event_players set ghost_switches = jsonb_build_array(jsonb_build_object(''team_id'', switch_team_id, ''after'', switch_after))
             where switch_team_id is not null and switch_after is not null and ghost_switches is null';
    drop index if exists one_ghost_per_event;
    alter table event_players drop column switch_team_id, drop column if exists switch_after;
  end if;
end $$;

-- only one ghost player per event
create unique index if not exists one_ghost_per_event on event_players (event_id) where ghost_switches is not null;

-- Make the new column visible to the app straight away.
notify pgrst, 'reload schema';
