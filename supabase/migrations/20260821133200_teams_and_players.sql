create table public.teams (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  name text not null,
  season text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (club_id, name, season)
);

create table public.players (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid references auth.users(id) on delete set null,
  display_name text not null,
  date_of_birth date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.team_players (
  team_id uuid not null references public.teams(id) on delete cascade,
  player_id uuid not null references public.players(id) on delete cascade,
  cricket_role text not null default 'all_rounder'
    check (cricket_role in ('batter', 'bowler', 'all_rounder', 'wicketkeeper')),
  status text not null default 'active'
    check (status in ('active', 'inactive', 'guest')),
  joined_at timestamptz not null default now(),
  primary key (team_id, player_id)
);

create index teams_club_idx on public.teams(club_id);

create trigger teams_set_updated_at before update on public.teams
for each row execute function public.set_updated_at();
create trigger players_set_updated_at before update on public.players
for each row execute function public.set_updated_at();
