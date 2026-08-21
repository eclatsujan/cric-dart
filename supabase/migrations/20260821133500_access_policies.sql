alter table public.profiles enable row level security;
alter table public.rulesets enable row level security;
alter table public.clubs enable row level security;
alter table public.club_memberships enable row level security;
alter table public.teams enable row level security;
alter table public.players enable row level security;
alter table public.team_players enable row level security;
alter table public.matches enable row level security;
alter table public.match_teams enable row level security;
alter table public.match_players enable row level security;
alter table public.innings enable row level security;
alter table public.deliveries enable row level security;
alter table public.captaincy_events enable row level security;
alter table public.audit_events enable row level security;

create policy profiles_select on public.profiles for select
using (id = auth.uid() or public.is_super_admin());
create policy profiles_update on public.profiles for update
using (id = auth.uid() or public.is_super_admin())
with check (id = auth.uid() or public.is_super_admin());

create policy rulesets_public_read on public.rulesets for select using (true);
create policy rulesets_super_admin_write on public.rulesets for all
using (public.is_super_admin()) with check (public.is_super_admin());

create policy clubs_public_read on public.clubs for select
using (status = 'active' or public.has_club_role(id, array['admin', 'editor', 'member', 'player']));
create policy clubs_verified_create on public.clubs for insert
with check (owner_id = auth.uid());
create policy clubs_admin_update on public.clubs for update
using (public.has_club_role(id, array['admin']))
with check (public.has_club_role(id, array['admin']));
create policy clubs_admin_delete on public.clubs for delete
using (public.has_club_role(id, array['admin']) or public.is_super_admin());

create policy memberships_read on public.club_memberships for select
using (user_id = auth.uid() or public.has_club_role(club_id, array['admin', 'editor']));
create policy memberships_admin_insert on public.club_memberships for insert
with check (public.has_club_role(club_id, array['admin']));
create policy memberships_admin_update on public.club_memberships for update
using (public.has_club_role(club_id, array['admin']))
with check (public.has_club_role(club_id, array['admin']));
create policy memberships_admin_delete on public.club_memberships for delete
using (public.has_club_role(club_id, array['admin']));

create policy teams_member_read on public.teams for select
using (public.has_club_role(club_id, array['admin', 'editor', 'member', 'player']));
create policy teams_editor_write on public.teams for all
using (public.has_club_role(club_id, array['admin', 'editor']))
with check (public.has_club_role(club_id, array['admin', 'editor']));

create policy players_member_read on public.players for select
using (exists (
  select 1 from public.team_players tp
  join public.teams t on t.id = tp.team_id
  where tp.player_id = players.id
    and public.has_club_role(t.club_id, array['admin', 'editor', 'member', 'player'])
));
create policy players_insert_authenticated on public.players for insert
with check (auth.uid() is not null);
create policy players_admin_update on public.players for update
using (public.is_super_admin() or exists (
  select 1 from public.team_players tp
  join public.teams t on t.id = tp.team_id
  where tp.player_id = players.id and public.has_club_role(t.club_id, array['admin', 'editor'])
))
with check (public.is_super_admin() or exists (
  select 1 from public.team_players tp
  join public.teams t on t.id = tp.team_id
  where tp.player_id = players.id and public.has_club_role(t.club_id, array['admin', 'editor'])
));
create policy players_admin_delete on public.players for delete
using (public.is_super_admin() or exists (
  select 1 from public.team_players tp
  join public.teams t on t.id = tp.team_id
  where tp.player_id = players.id and public.has_club_role(t.club_id, array['admin', 'editor'])
));

create policy team_players_member_read on public.team_players for select
using (exists (
  select 1 from public.teams t
  where t.id = team_players.team_id
    and public.has_club_role(t.club_id, array['admin', 'editor', 'member', 'player'])
));
create policy team_players_editor_write on public.team_players for all
using (exists (
  select 1 from public.teams t
  where t.id = team_players.team_id and public.has_club_role(t.club_id, array['admin', 'editor'])
))
with check (exists (
  select 1 from public.teams t
  where t.id = team_players.team_id and public.has_club_role(t.club_id, array['admin', 'editor'])
));

create policy matches_public_or_member_read on public.matches for select
using (status in ('live', 'completed', 'abandoned', 'no_result')
  or public.has_club_role(club_id, array['admin', 'editor', 'member', 'player']));
create policy matches_editor_insert on public.matches for insert
with check (public.has_club_role(club_id, array['admin', 'editor']) and created_by = auth.uid());
create policy matches_editor_update on public.matches for update
using (public.has_club_role(club_id, array['admin', 'editor']))
with check (public.has_club_role(club_id, array['admin', 'editor']));

create policy match_teams_read on public.match_teams for select
using (public.can_view_match(match_id));
create policy match_teams_editor_write on public.match_teams for all
using (exists (
  select 1 from public.matches m
  where m.id = match_teams.match_id and public.has_club_role(m.club_id, array['admin', 'editor'])
))
with check (exists (
  select 1 from public.matches m
  where m.id = match_teams.match_id and public.has_club_role(m.club_id, array['admin', 'editor'])
));

create policy match_players_read on public.match_players for select
using (exists (
  select 1 from public.match_teams mt
  where mt.id = match_players.match_team_id and public.can_view_match(mt.match_id)
));
create policy match_players_editor_write on public.match_players for all
using (exists (
  select 1 from public.match_teams mt
  join public.matches m on m.id = mt.match_id
  where mt.id = match_players.match_team_id and public.has_club_role(m.club_id, array['admin', 'editor'])
))
with check (exists (
  select 1 from public.match_teams mt
  join public.matches m on m.id = mt.match_id
  where mt.id = match_players.match_team_id and public.has_club_role(m.club_id, array['admin', 'editor'])
));

create policy innings_read on public.innings for select
using (public.can_view_match(match_id));
create policy innings_editor_write on public.innings for all
using (exists (
  select 1 from public.matches m
  where m.id = innings.match_id and public.has_club_role(m.club_id, array['admin', 'editor'])
))
with check (exists (
  select 1 from public.matches m
  where m.id = innings.match_id and public.has_club_role(m.club_id, array['admin', 'editor'])
));

create policy deliveries_read on public.deliveries for select
using (exists (
  select 1 from public.innings i where i.id = deliveries.innings_id and public.can_view_match(i.match_id)
));
create policy deliveries_editor_write on public.deliveries for all
using (exists (
  select 1 from public.innings i
  join public.matches m on m.id = i.match_id
  where i.id = deliveries.innings_id and public.has_club_role(m.club_id, array['admin', 'editor'])
))
with check (recorded_by = auth.uid() and exists (
  select 1 from public.innings i
  join public.matches m on m.id = i.match_id
  where i.id = deliveries.innings_id and public.has_club_role(m.club_id, array['admin', 'editor'])
));

create policy captaincy_events_read on public.captaincy_events for select
using (exists (
  select 1 from public.match_teams mt where mt.id = captaincy_events.match_team_id and public.can_view_match(mt.match_id)
));
create policy captaincy_events_editor_write on public.captaincy_events for all
using (exists (
  select 1 from public.match_teams mt
  join public.matches m on m.id = mt.match_id
  where mt.id = captaincy_events.match_team_id and public.has_club_role(m.club_id, array['admin', 'editor'])
))
with check (recorded_by = auth.uid());

create policy audit_admin_read on public.audit_events for select
using (public.is_super_admin() or public.has_club_role(club_id, array['admin']));
create policy audit_insert_authenticated on public.audit_events for insert
with check (actor_id = auth.uid() or public.is_super_admin());
