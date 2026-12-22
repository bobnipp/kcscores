-- Makes GHIN required for every saved player.
-- Run after add-ghin.sql AND after every existing player has a GHIN in the app.
-- If anyone is still missing one, this stops with an error and changes nothing.
-- To see who is missing one:  select name from players where ghin is null order by name;
alter table players alter column ghin set not null;
