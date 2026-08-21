create table public.innings (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  innings_number integer not null check (innings_number > 0),
  batting_team_id uuid not null references public.teams(id) on delete restrict,
  fielding_team_id uuid not null references public.teams(id) on delete restrict,
  status text not null default 'scheduled'
    check (status in ('scheduled', 'live', 'completed', 'declared', 'forfeited')),
  target_runs integer check (target_runs is null or target_runs >= 0),
  total_runs integer not null default 0 check (total_runs >= 0),
  wickets integer not null default 0 check (wickets >= 0),
  legal_balls integer not null default 0 check (legal_balls >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (match_id, innings_number),
  check (batting_team_id <> fielding_team_id)
);

create table public.deliveries (
  id uuid primary key default gen_random_uuid(),
  innings_id uuid not null references public.innings(id) on delete cascade,
  delivery_sequence integer not null check (delivery_sequence > 0),
  over_number integer not null check (over_number >= 0),
  ball_number integer not null check (ball_number > 0),
  striker_id uuid not null references public.players(id) on delete restrict,
  non_striker_id uuid not null references public.players(id) on delete restrict,
  bowler_id uuid not null references public.players(id) on delete restrict,
  batter_runs integer not null default 0 check (batter_runs >= 0),
  extra_runs integer not null default 0 check (extra_runs >= 0),
  extras jsonb not null default '{}'::jsonb,
  is_legal boolean not null default true,
  wicket_kind text,
  dismissed_player_id uuid references public.players(id) on delete restrict,
  fielders jsonb not null default '[]'::jsonb,
  recorded_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (innings_id, delivery_sequence)
);

alter table public.captaincy_events
  add constraint captaincy_events_effective_delivery_fk
  foreign key (effective_delivery_id) references public.deliveries(id) on delete set null;

create table public.audit_events (
  id uuid primary key default gen_random_uuid(),
  club_id uuid references public.clubs(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  entity_type text not null,
  entity_id uuid not null,
  action text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index innings_match_idx on public.innings(match_id, innings_number);
create index deliveries_innings_idx on public.deliveries(innings_id, delivery_sequence);
create index audit_events_entity_idx on public.audit_events(entity_type, entity_id, created_at);

create trigger innings_set_updated_at before update on public.innings
for each row execute function public.set_updated_at();

create or replace function public.can_view_match(target_match_id uuid)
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
        m.status in ('live', 'completed', 'abandoned', 'no_result')
        or public.has_club_role(m.club_id, array['admin', 'editor', 'member', 'player'])
      )
  );
$$;

create or replace function public.validate_match_captain()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  captain_id uuid;
begin
  select match_captain_id into captain_id
  from public.match_teams
  where id = new.match_team_id;

  if captain_id is not null and not exists (
    select 1 from public.match_players
    where match_team_id = new.match_team_id and player_id = captain_id
  ) then
    raise exception 'Match captain must be in the nominated match squad';
  end if;
  return new;
end;
$$;

create constraint trigger match_players_validate_captain
  after insert or update on public.match_players
  deferrable initially deferred
  for each row execute function public.validate_match_captain();

create or replace function public.validate_match_team_captain()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.match_captain_id is not null and not exists (
    select 1 from public.match_players
    where match_team_id = new.id and player_id = new.match_captain_id
  ) then
    raise exception 'Match captain must be in the nominated match squad';
  end if;
  return new;
end;
$$;

create constraint trigger match_teams_validate_captain
  after insert or update on public.match_teams
  deferrable initially deferred
  for each row execute function public.validate_match_team_captain();
