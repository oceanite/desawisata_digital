// NFR | WBS 3.3.8 — penyusun CSV (RFC 4180) untuk ekspor admin.
// - Pemisah koma, baris CRLF, diawali BOM UTF-8 agar Excel membaca huruf
//   non-ASCII dengan benar.
// - Sel yang memuat koma, kutip, atau baris baru dikutip; kutip digandakan.
// - Teks yang diawali = + - @ (atau tab/CR) diberi awalan ' agar tidak
//   dijalankan sebagai rumus saat dibuka di spreadsheet (CSV injection).
//   Angka (num) tidak diubah, jadi nilai negatif tetap angka.
import 'dart:convert';

const bomUtf8 = '\uFEFF';

String selCsv(Object? v) {
  if (v == null) return '';
  if (v is bool) return v ? 'true' : 'false';
  if (v is num) return v.toString();
  var s = v is DateTime
      ? v.toUtc().toIso8601String()
      : v is Map || v is List
          ? jsonEncode(v)
          : v.toString();
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp('[",\r\n]'))) s = '"${s.replaceAll('"', '""')}"';
  return s;
}

/// Susun CSV dari kepala kolom dan baris (urutan sel = urutan kolom).
String keCsv(List<String> kolom, Iterable<List<Object?>> baris) {
  final b = StringBuffer(bomUtf8)..write(kolom.map(selCsv).join(','));
  for (final r in baris) {
    b
      ..write('\r\n')
      ..write(r.map(selCsv).join(','));
  }
  b.write('\r\n');
  return b.toString();
}

/// Susun CSV dari daftar peta; kolom = gabungan kunci menurut urutan
/// kemunculan pertama (kolom yang tak ada di suatu baris jadi sel kosong).
String petaKeCsv(List<Map<String, Object?>> rows, {List<String>? kolom}) {
  final k = kolom ??
      [
        for (final r in rows) ...r.keys,
      ].fold<List<String>>([], (a, x) => a.contains(x) ? a : (a..add(x)));
  return keCsv(k, rows.map((r) => [for (final c in k) r[c]]));
}

/// Nama berkas aman: `desawisata_<nama>_<yyyyMMdd-HHmmss>.csv`
String namaBerkasCsv(String nama, DateTime waktu) {
  String d2(int n) => n.toString().padLeft(2, '0');
  final w = waktu;
  final cap = '${w.year}${d2(w.month)}${d2(w.day)}-${d2(w.hour)}${d2(w.minute)}${d2(w.second)}';
  final aman = nama.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return 'desawisata_${aman}_$cap.csv';
}
