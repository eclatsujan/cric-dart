import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_auth_app/services/supabase_rows.dart';

void main() {
  test('normalizes a Supabase row list', () {
    final rows = normalizeSupabaseRows([
      {'id': 'team-1'},
      {'id': 'team-2'},
    ]);

    expect(rows, hasLength(2));
    expect(rows.last['id'], 'team-2');
  });

  test('normalizes a single Supabase row object', () {
    final rows = normalizeSupabaseRows({'id': 'match-1'});

    expect(rows, hasLength(1));
    expect(rows.single['id'], 'match-1');
  });

  test('rejects an invalid Supabase response shape', () {
    expect(() => normalizeSupabaseRows('unexpected'), throwsFormatException);
  });
}
