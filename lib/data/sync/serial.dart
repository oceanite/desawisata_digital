// UC-04 | WBS 3.3.2 — konversi baris lokal ⇄ JSON Supabase.
import 'package:drift/drift.dart';

String camelKeSnake(String s) =>
    s.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

/// DateTime → ISO-8601 UTC (timestamptz), sisanya apa adanya.
class _ServerSerializer extends ValueSerializer {
  const _ServerSerializer();

  @override
  T fromJson<T>(dynamic json) => driftRuntimeOptions.defaultSerializer.fromJson<T>(json);

  @override
  dynamic toJson<T>(T value) => value is DateTime ? value.toUtc().toIso8601String() : value;
}

/// Data class Drift → payload JSON snake_case untuk dikirim ke server.
/// updated_at tidak dikirim (selalu ditetapkan trigger server), kecuali
/// [denganUpdatedAt] (dipakai ekspor CSV).
Map<String, dynamic> keServer(DataClass row, {bool denganUpdatedAt = false}) {
  final camel = row.toJson(serializer: const _ServerSerializer());
  return {
    for (final e in camel.entries)
      if (denganUpdatedAt || e.key != 'updatedAt') camelKeSnake(e.key): e.value,
  };
}
