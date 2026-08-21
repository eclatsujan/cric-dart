alter table public.deliveries
  add constraint deliveries_wicket_kind_check
  check (
    wicket_kind is null
    or wicket_kind in (
      'bowled', 'caught', 'caught_and_bowled', 'lbw', 'run_out',
      'stumped', 'hit_wicket', 'retired_hurt'
    )
  );

create or replace function public.validate_delivery_rules()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  legal_delivery_count integer;
  previous_bowler_id uuid;
  previous_over_number integer;
  extra_type text := coalesce(new.extras ->> 'type', 'none');
begin
  if new.striker_id = new.non_striker_id then
    raise exception 'Striker and non-striker must be different players';
  end if;

  if extra_type not in ('none', 'wide', 'no_ball', 'bye', 'leg_bye', 'penalty') then
    raise exception 'Unsupported delivery extra type: %', extra_type;
  end if;

  if extra_type in ('wide', 'no_ball') and new.is_legal then
    raise exception 'Wides and no-balls are not legal deliveries';
  end if;

  if extra_type in ('wide', 'no_ball') and new.extra_runs < 1 then
    raise exception 'Wides and no-balls must add at least one extra run';
  end if;

  select count(*) filter (where is_legal)
    into legal_delivery_count
  from public.deliveries
  where innings_id = new.innings_id;

  if new.over_number <> legal_delivery_count / 6
     or new.ball_number <> (legal_delivery_count % 6) + 1 then
    raise exception 'Delivery must use the next legal over and ball position';
  end if;

  if legal_delivery_count > 0 then
    select d.bowler_id, d.over_number
      into previous_bowler_id, previous_over_number
    from public.deliveries d
    where d.innings_id = new.innings_id
    order by d.delivery_sequence desc
    limit 1;

    if previous_over_number = new.over_number
       and previous_bowler_id <> new.bowler_id then
      raise exception 'The same bowler must complete the current over';
    end if;

    if previous_over_number < new.over_number
       and previous_bowler_id = new.bowler_id then
      raise exception 'A bowler cannot bowl consecutive overs';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists deliveries_validate_rules on public.deliveries;
create trigger deliveries_validate_rules
before insert or update on public.deliveries
for each row execute function public.validate_delivery_rules();
