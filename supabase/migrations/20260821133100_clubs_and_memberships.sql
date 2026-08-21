create table public.clubs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  name text not null,
  slug text not null unique,
  logo_url text,
  location text,
  timezone text not null default 'UTC',
  contact_email text,
  status text not null default 'active'
    check (status in ('pending', 'active', 'suspended', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.club_memberships (
  id uuid primary key default gen_random_uuid(),
  club_id uuid not null references public.clubs(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member'
    check (role in ('admin', 'editor', 'member', 'player')),
  status text not null default 'active'
    check (status in ('invited', 'active', 'suspended', 'removed')),
  invited_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (club_id, user_id)
);

create index club_memberships_user_idx on public.club_memberships(user_id, status);
create index club_memberships_club_idx on public.club_memberships(club_id, status);

create trigger clubs_set_updated_at before update on public.clubs
for each row execute function public.set_updated_at();
create trigger memberships_set_updated_at before update on public.club_memberships
for each row execute function public.set_updated_at();

create or replace function public.has_club_role(target_club_id uuid, allowed_roles text[])
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_super_admin()
    or exists (
      select 1 from public.clubs c
      where c.id = target_club_id and c.owner_id = auth.uid()
    )
    or exists (
      select 1 from public.club_memberships m
      where m.club_id = target_club_id
        and m.user_id = auth.uid()
        and m.status = 'active'
        and m.role = any(allowed_roles)
    );
$$;
