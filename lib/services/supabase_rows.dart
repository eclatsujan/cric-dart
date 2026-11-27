List<Map<String, dynamic>> normalizeSupabaseRows(dynamic response) {
  if (response is List) {
    return response
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }
  if (response is Map) {
    return [Map<String, dynamic>.from(response)];
  }
  throw const FormatException('Expected a Supabase row list or object.');
}
