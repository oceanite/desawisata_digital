// WBS 3.3.1–3.3.2 — provider inti Riverpod (DB lokal, Supabase, sesi,
// profil, penulis lokal).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/db/database.dart';
import 'data/local_writer.dart';
import 'data/sync/sync_controller.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Sesi Supabase (tersimpan di perangkat → tetap ada saat offline).
final sesiProvider = StreamProvider<Session?>((ref) async* {
  final auth = ref.watch(supabaseProvider).auth;
  yield auth.currentSession;
  yield* auth.onAuthStateChange.map((e) => e.session);
});

String? uidSaya(Ref ref) => ref.watch(sesiProvider).value?.user.id;

/// Profil pengguna yang login, dibaca dari DB lokal (peran tersedia offline).
final profilSayaProvider = StreamProvider<Profil?>((ref) {
  final uid = uidSaya(ref);
  if (uid == null) return Stream.value(null);
  return ref.watch(databaseProvider).pantauProfil(uid);
});

final penulisProvider = Provider<PenulisLokal>((ref) {
  return PenulisLokal(
    ref.watch(databaseProvider),
    setelahTulis: () => ref.read(syncProvider.notifier).mintaSinkron(),
  );
});
