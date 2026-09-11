create table public.team_managers (
  team_id uuid not null references public.teams(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'manager'
    check (role in ('manager', 'scorer')),
  status text not null default 'active'
    check (status in ('invited', 'active', 'suspended', 'removed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (team_id, user_id)
);

create index team_managers_user_idx on public.team_managers(user_id, status);
create index team_managers_team_idx on public.team_managers(team_id, status);

create trigger team_managers_set_updated_at before update on public.team_managers
for each row execute function public.set_updated_at();

alter table public.team_managers enable row level security;

create or replace function public.can_manage_team(target_team_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_super_admin()
    or exists (
      select 1 from public.teams t
      where t.id = target_team_id
        and public.has_club_role(t.club_id, array['admin'])
    )
    or exists (
      select 1 from public.team_managers tm
      where tm.team_id = target_team_id
        and tm.user_id = auth.uid()
        and tm.status = 'active'
    );
$$;

create or replace function public.can_manage_match(target_match_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.matches m
    where m.id = target_match_id
      and (
        public.has_club_role(m.club_id, array['admin'])
        or public.can_manage_team(m.home_team_id)
        or public.can_manage_team(m.away_team_id)
      )
  );
$$;

create policy team_managers_read on public.team_managers for select
using (user_id = auth.uid() or public.can_manage_team(team_id));

create policy team_managers_admin_write on public.team_managers for all
using (exists (
  select 1 from public.teams t
  where t.id = team_managers.team_id
    and public.has_club_role(t.club_id, array['admin'])
))
with check (exists (
  select 1 from public.teams t
  where t.id = team_managers.team_id
    and public.has_club_role(t.club_id, array['admin'])
));

drop policy if exists teams_member_read on public.teams;
create policy teams_member_or_manager_read on public.teams for select
using (public.has_club_role(club_id, array['admin', 'editor', 'member', 'player'])
  or public.can_manage_team(id));

drop policy if exists teams_editor_write on public.teams;
create policy teams_editor_or_manager_write on public.teams for all
using (public.has_club_role(club_id, array['admin', 'editor'])
  or public.can_manage_team(id))
with check (public.has_club_role(club_id, array['admin', 'editor'])
  or public.can_manage_team(id));

drop policy if exists team_players_member_read on public.team_players;
create policy team_players_member_or_manager_read on public.team_players for select
using (public.has_club_role((select club_id from public.teams where id = team_players.team_id), array['admin', 'editor', 'member', 'player'])
  or public.can_manage_team(team_id));

drop policy if exists team_players_editor_write on public.team_players;
create policy team_players_editor_or_manager_write on public.team_players for all
using (
  public.can_manage_team(team_id)
  or public.has_club_role((select club_id from public.teams where id = team_players.team_id), array['admin', 'editor'])
)
with check (
  public.can_manage_team(team_id)
  or public.has_club_role((select club_id from public.teams where id = team_players.team_id), array['admin', 'editor'])
);

drop policy if exists matches_public_or_member_read on public.matches;
create policy matches_public_member_or_manager_read on public.matches for select
using (
  status in ('live', 'completed', 'abandoned', 'no_result')
  or public.has_club_role(club_id, array['admin', 'editor', 'member', 'player'])
  or public.can_manage_match(id)
);

drop policy if exists matches_admin_insert on public.matches;
drop policy if exists matches_editor_insert on public.matches;
create policy matches_team_manager_insert on public.matches for insert
with check (
  created_by = auth.uid()
  and (
    public.can_manage_team(home_team_id)
    or public.can_manage_team(away_team_id)
  )
);

drop policy if exists matches_admin_update on public.matches;
drop policy if exists matches_editor_update on public.matches;
create policy matches_team_manager_update on public.matches for update
using (public.can_manage_match(id))
with check (public.can_manage_match(id));

drop policy if exists match_teams_admin_write on public.match_teams;
create policy match_teams_manager_write on public.match_teams for all
using (public.can_manage_match(match_id))
with check (public.can_manage_match(match_id));

drop policy if exists match_players_admin_write on public.match_players;
create policy match_players_manager_write on public.match_players for all
using (exists (
  select 1 from public.match_teams mt
  where mt.id = match_players.match_team_id
    and public.can_manage_match(mt.match_id)
))
with check (exists (
  select 1 from public.match_teams mt
  where mt.id = match_players.match_team_id
    and public.can_manage_match(mt.match_id)
));

drop policy if exists innings_admin_write on public.innings;
create policy innings_manager_write on public.innings for all
using (public.can_manage_match(match_id))
with check (public.can_manage_match(match_id));

drop policy if exists deliveries_admin_write on public.deliveries;
create policy deliveries_manager_write on public.deliveries for all
using (exists (
  select 1 from public.innings i
  where i.id = deliveries.innings_id
    and public.can_manage_match(i.match_id)
))
with check (
  recorded_by = auth.uid()
  and exists (
    select 1 from public.innings i
    where i.id = deliveries.innings_id
      and public.can_manage_match(i.match_id)
  )
);
