create or replace function public.validate_match_teams()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if not exists (
    select 1
    from public.teams home_team
    join public.teams away_team on away_team.id = new.away_team_id
    where home_team.id = new.home_team_id
      and home_team.club_id = new.club_id
      and away_team.club_id = new.club_id
      and new.home_team_id <> new.away_team_id
  ) then
    raise exception 'A match requires two different teams from the same Club';
  end if;
  return new;
end;
$$;

create trigger matches_validate_teams
before insert or update on public.matches
for each row execute function public.validate_match_teams();

drop policy if exists matches_editor_insert on public.matches;
drop policy if exists matches_editor_update on public.matches;
create policy matches_admin_insert on public.matches for insert
with check (public.has_club_role(club_id, array['admin']) and created_by = auth.uid());
create policy matches_admin_update on public.matches for update
using (public.has_club_role(club_id, array['admin']))
with check (public.has_club_role(club_id, array['admin']));

drop policy if exists match_teams_editor_write on public.match_teams;
create policy match_teams_admin_write on public.match_teams for all
using (exists (
  select 1 from public.matches m
  where m.id = match_teams.match_id
    and public.has_club_role(m.club_id, array['admin'])
))
with check (exists (
  select 1 from public.matches m
  where m.id = match_teams.match_id
    and public.has_club_role(m.club_id, array['admin'])
));

drop policy if exists match_players_editor_write on public.match_players;
create policy match_players_admin_write on public.match_players for all
using (exists (
  select 1 from public.match_teams mt
  join public.matches m on m.id = mt.match_id
  where mt.id = match_players.match_team_id
    and public.has_club_role(m.club_id, array['admin'])
))
with check (exists (
  select 1 from public.match_teams mt
  join public.matches m on m.id = mt.match_id
  where mt.id = match_players.match_team_id
    and public.has_club_role(m.club_id, array['admin'])
));

drop policy if exists innings_editor_write on public.innings;
create policy innings_admin_write on public.innings for all
using (exists (
  select 1 from public.matches m
  where m.id = innings.match_id
    and public.has_club_role(m.club_id, array['admin'])
))
with check (exists (
  select 1 from public.matches m
  where m.id = innings.match_id
    and public.has_club_role(m.club_id, array['admin'])
));

drop policy if exists deliveries_editor_write on public.deliveries;
create policy deliveries_admin_write on public.deliveries for all
using (exists (
  select 1 from public.innings i
  join public.matches m on m.id = i.match_id
  where i.id = deliveries.innings_id
    and public.has_club_role(m.club_id, array['admin'])
))
with check (recorded_by = auth.uid() and exists (
  select 1 from public.innings i
  join public.matches m on m.id = i.match_id
  where i.id = deliveries.innings_id
    and public.has_club_role(m.club_id, array['admin'])
));
