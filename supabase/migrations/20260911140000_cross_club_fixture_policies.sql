-- Allow authenticated users to discover active teams as possible opponents.
drop policy if exists teams_member_or_manager_read on public.teams;
create policy teams_active_or_manager_read on public.teams for select
using (
  auth.uid() is not null
  and
  exists (
    select 1
    from public.clubs c
    where c.id = teams.club_id and c.status = 'active'
  )
  or public.can_manage_team(id)
);

-- A match is owned by its home team's Club, but the away team may be from
-- another active Club. The creator must still manage one participating team.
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
      and home_team.id <> away_team.id
      and exists (
        select 1 from public.clubs c
        where c.id = away_team.club_id and c.status = 'active'
      )
  ) then
    raise exception 'A match requires two different teams from active Clubs';
  end if;
  return new;
end;
$$;

drop policy if exists matches_team_manager_insert on public.matches;
create policy matches_team_manager_insert on public.matches for insert
with check (
  created_by = auth.uid()
  and (
    public.can_manage_team(home_team_id)
    or public.can_manage_team(away_team_id)
  )
);
