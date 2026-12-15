// DesaWisata Digital — prototipe aplikasi koperasi desa wisata.
// WBS 3.3.1 — titik masuk: inisialisasi Supabase, locale id_ID, Riverpod.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/env.dart';
import 'core/notifikasi.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'data/sync/sync_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  if (!Env.lengkap) {
    runApp(const _KonfigurasiKurang());
    return;
  }
  // Kunci anon (legacy) maupun publishable diterima parameter yang sama.
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseAnonKey);
  runApp(const ProviderScope(child: DesaWisataApp()));
}

class DesaWisataApp extends ConsumerWidget {
  const DesaWisataApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hidupkan pengendali sinkron sejak awal (pemicu koneksi & berkala)
    // tanpa membangun ulang seluruh aplikasi saat statusnya berubah.
    ref.listen(syncProvider, (_, _) {});

    return MaterialApp.router(
      title: 'DesaWisata Digital',
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi(),
      routerConfig: ref.watch(routerProvider),
      scaffoldMessengerKey: kunciPesan,
      locale: const Locale('id'),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

class _KonfigurasiKurang extends StatelessWidget {
  const _KonfigurasiKurang();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: temaAplikasi(),
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Konfigurasi belum lengkap.\n\nBuild ulang dengan:\n'
              '--dart-define=SUPABASE_URL=...\n--dart-define=SUPABASE_ANON_KEY=...',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}
