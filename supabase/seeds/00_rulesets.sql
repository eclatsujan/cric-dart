insert into public.rulesets (code, name, version, settings)
values
  (
    'club-limited-overs',
    'Club limited overs',
    'initial',
    '{"innings": 1, "max_overs": null, "max_wickets": 10, "supports_declaration": false}'::jsonb
  ),
  (
    'club-t20',
    'Club T20',
    'initial',
    '{"innings": 1, "max_overs": 20, "max_wickets": 10, "supports_declaration": false}'::jsonb
  ),
  (
    'club-test',
    'Club multi-innings',
    'initial',
    '{"innings": 2, "max_overs": null, "max_wickets": 10, "supports_declaration": true}'::jsonb
  )
on conflict (code) do update
set name = excluded.name,
    version = excluded.version,
    settings = excluded.settings;
