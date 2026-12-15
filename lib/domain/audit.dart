// BR-06 / NFR | WBS 3.3.8 — tampilan jejak audit: ringkas perubahan antara
// nilai_lama dan nilai_baru (to_jsonb baris) per kolom.

/// Tabel yang dicatat trigger zz_audit di server.
const tabelTeraudit = ['reservasi', 'pembayaran', 'homestays', 'musim', 'pengaturan'];

const labelAksiAudit = {'INSERT': 'Dibuat', 'UPDATE': 'Diubah', 'DELETE': 'Dihapus'};

/// Kolom teknis yang selalu berubah dan tidak perlu ditampilkan.
const _abaikan = {'updated_at', 'created_at'};

typedef PerubahanKolom = ({String kolom, Object? lama, Object? baru});

/// Kolom yang berbeda antara [lama] dan [baru]. INSERT (lama null) dan
/// DELETE (baru null) menghasilkan semua kolom yang berisi.
List<PerubahanKolom> perubahanAudit(Map<String, dynamic>? lama, Map<String, dynamic>? baru) {
  final kunci = <String>{...?lama?.keys, ...?baru?.keys}..removeAll(_abaikan);
  final hasil = <PerubahanKolom>[];
  for (final k in kunci.toList()..sort()) {
    final a = lama?[k], b = baru?[k];
    if (lama != null && baru != null && _sama(a, b)) continue;
    if (lama == null && b == null) continue;
    if (baru == null && a == null) continue;
    hasil.add((kolom: k, lama: a, baru: b));
  }
  return hasil;
}

bool _sama(Object? a, Object? b) {
  if (a is num && b is num) return a == b;
  return '$a' == '$b';
}

String teksNilaiAudit(Object? v) => switch (v) {
      null => '—',
      String s when s.isEmpty => '""',
      _ => '$v',
    };
