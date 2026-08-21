create table public.matches (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  home_team_id uuid not null references public.teams(id) on delete restrict,
  away_team_id uuid not null references public.teams(id) on delete restrict,
  ruleset_id uuid not null references public.rulesets(id) on delete restrict,
  format text not null default 'club_limited_overs',
  venue text,
  scheduled_at timestamptz,
  status text not null default 'draft'
    check (status in ('draft', 'scheduled', 'live', 'completed', 'abandoned', 'no_result', 'cancelled')),
  toss_winner_team_id uuid references public.teams(id) on delete restrict,
  toss_decision text check (toss_decision in ('bat', 'field')),
  started_at timestamptz,
  completed_at timestamptz,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (home_team_id <> away_team_id)
);

create table public.match_teams (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  team_id uuid not null references public.teams(id) on delete restrict,
  match_captain_id uuid references public.players(id) on delete restrict,
  acting_captain_id uuid references public.players(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (match_id, team_id)
);

create table public.match_players (
  match_team_id uuid not null references public.match_teams(id) on delete cascade,
  player_id uuid not null references public.players(id) on delete restrict,
  squad_status text not null default 'nominated'
    check (squad_status in ('nominated', 'playing_xi', 'replacement', 'withdrawn')),
  batting_position integer check (batting_position is null or batting_position > 0),
  is_wicketkeeper boolean not null default false,
  primary key (match_team_id, player_id)
);

create table public.captaincy_events (
  id uuid primary key default gen_random_uuid(),
  match_team_id uuid not null references public.match_teams(id) on delete cascade,
  from_player_id uuid references public.players(id) on delete restrict,
  to_player_id uuid not null references public.players(id) on delete restrict,
  event_type text not null
    check (event_type in ('nominated', 'changed_before_play', 'acting_during_match', 'restored')),
  effective_delivery_id uuid,
  reason text,
  recorded_by uuid not null references auth.users(id) on delete restrict,
  recorded_at timestamptz not null default now()
);

create index matches_club_status_idx on public.matches(club_id, status);
create index matches_scheduled_idx on public.matches(scheduled_at);
create index match_players_player_idx on public.match_players(player_id);

create trigger matches_set_updated_at before update on public.matches
for each row execute function public.set_updated_at();
create trigger match_teams_set_updated_at before update on public.match_teams
for each row execute function public.set_updated_at();
