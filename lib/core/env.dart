// WBS 3.3.1 — konfigurasi build lewat --dart-define (tanpa rahasia di repo).
//   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
//               --dart-define=SUPABASE_ANON_KEY=eyJ... \
//               --dart-define=VERIFY_URL=https://.../   (opsional)
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// UC-12 — alamat halaman verifikasi publik (web-verify), mis.
  /// https://koperasi.github.io/desawisata/ . Opsional; tanpa ini QR
  /// hanya berisi token (tetap bisa dipindai petugas mutu).
  static const verifyUrl = String.fromEnvironment('VERIFY_URL');

  static bool get lengkap => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
