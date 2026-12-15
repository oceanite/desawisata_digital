// UC-02 / UC-03 / UC-06 | WBS 3.3.8 — uji aturan bisnis di klien.
// Angka harapan BR-03 sama dengan hasil trigger server pada seed Tahap 1.
import 'package:desawisata_digital/domain/kapasitas.dart';
import 'package:desawisata_digital/domain/kode.dart';
import 'package:desawisata_digital/domain/status.dart';
import 'package:desawisata_digital/domain/tarif.dart';
import 'package:flutter_test/flutter_test.dart';

final _musim = <PeriodeMusim>[
  (nama: 'Libur akhir tahun', mulai: DateTime(2026, 12, 20), selesai: DateTime(2027, 1, 5), faktor: 1.3),
  (nama: 'Libur sekolah', mulai: DateTime(2027, 6, 14), selesai: DateTime(2027, 7, 16), faktor: 1.3),
];

Pemakaian _p(String id, String ci, String co, int tamu, [String status = 'dipesan', String hs = 'H1']) => (
      id: id,
      homestayId: hs,
      checkin: DateTime.parse(ci),
      checkout: DateTime.parse(co),
      tamu: tamu,
      status: status,
    );

void main() {
  group('BR-03 tarif (sama dengan server)', () {
    test('musim penuh + agen: 450.000 × 3 × 1,3; komisi 10%', () {
      final t = hitungTarif(
        tarifDasar: 450000,
        checkin: DateTime(2026, 12, 21),
        checkout: DateTime(2026, 12, 24),
        musim: _musim,
        persenKomisi: 10,
        adaAgen: true,
      );
      expect(t.malam, 3);
      expect(t.faktor, 1.3);
      expect(t.namaMusim, 'Libur akhir tahun');
      expect(t.total, 1755000);
      expect(t.komisi, 175500);
      expect(t.bagianPengelola, 1579500);
    });

    test('satu malam beririsan musim → faktor tertinggi berlaku; tanpa agen komisi 0', () {
      final t = hitungTarif(
        tarifDasar: 400000,
        checkin: DateTime(2026, 12, 19),
        checkout: DateTime(2026, 12, 21),
        musim: _musim,
        persenKomisi: 10,
        adaAgen: false,
      );
      expect(t.total, 1040000);
      expect(t.komisi, 0);
      expect(t.bagianPengelola, 1040000);
    });

    test('check-out tepat di hari mulai musim → tidak kena musim', () {
      final t = hitungTarif(
        tarifDasar: 300000,
        checkin: DateTime(2026, 12, 18),
        checkout: DateTime(2026, 12, 20),
        musim: _musim,
        persenKomisi: 10,
        adaAgen: false,
      );
      expect(t.faktor, 1.0);
      expect(t.namaMusim, isNull);
      expect(t.total, 600000);
    });
  });

  group('BR-01 kapasitas', () {
    final ada = [
      _p('a', '2027-02-10', '2027-02-12', 4),
      _p('b', '2027-02-10', '2027-02-12', 5, 'dibatalkan'),
      _p('c', '2027-02-10', '2027-02-12', 5, 'dipesan', 'H2'),
      _p('d', '2027-02-12', '2027-02-14', 6), // mulai saat yang lain check-out
    ];
    HasilKapasitas cek(int tamu, {String ci = '2027-02-11', String co = '2027-02-12', String? kecuali}) =>
        cekKapasitas(
          kapasitasMaks: 6,
          homestayId: 'H1',
          checkin: DateTime.parse(ci),
          checkout: DateTime.parse(co),
          tamuBaru: tamu,
          pemakaian: ada,
          kecualiId: kecuali,
        );

    test('4 terisi + 3 baru > 6 → ditolak', () {
      final h = cek(3);
      expect(h.cukup, isFalse);
      expect(h.sisa, 2);
      expect(h.pesan, contains('tidak cukup'));
    });
    test('4 terisi + 2 baru = 6 → boleh', () => expect(cek(2).cukup, isTrue));
    test('reservasi dibatalkan & homestay lain tidak dihitung', () => expect(cek(2).terisi, 4));
    test('check-out di hari check-in orang lain tidak beririsan',
        () => expect(cek(6, ci: '2027-02-08', co: '2027-02-10').cukup, isTrue));
    test('perlu_tinjau tetap menghitung kapasitas', () {
      final h = cekKapasitas(
        kapasitasMaks: 6,
        homestayId: 'H1',
        checkin: DateTime(2027, 3, 1),
        checkout: DateTime(2027, 3, 2),
        tamuBaru: 1,
        pemakaian: [_p('x', '2027-03-01', '2027-03-02', 6, 'perlu_tinjau')],
      );
      expect(h.cukup, isFalse);
    });
    test('id ganda (reservasi lokal + okupansi) tidak dihitung dua kali', () {
      final h = cekKapasitas(
        kapasitasMaks: 6,
        homestayId: 'H1',
        checkin: DateTime(2027, 3, 1),
        checkout: DateTime(2027, 3, 2),
        tamuBaru: 2,
        pemakaian: [_p('x', '2027-03-01', '2027-03-02', 4), _p('x', '2027-03-01', '2027-03-02', 4)],
      );
      expect(h.terisi, 4);
      expect(h.cukup, isTrue);
    });
  });

  group('BR-04 transisi status (cermin server)', () {
    test('alur sah', () {
      expect(transisiSah('dipesan', 'check_in', 'pengelola'), isTrue);
      expect(transisiSah('check_in', 'check_out', 'pendamping'), isTrue);
      expect(transisiSah('dipesan', 'dibatalkan', 'pengelola'), isTrue);
      expect(transisiSah('perlu_tinjau', 'dipesan', 'admin'), isTrue);
    });
    test('alur tidak sah', () {
      expect(transisiSah('dipesan', 'check_out', 'admin'), isFalse);
      expect(transisiSah('check_out', 'dipesan', 'admin'), isFalse);
      expect(transisiSah('check_in', 'dibatalkan', 'pengelola'), isFalse);
      expect(transisiSah('perlu_tinjau', 'dipesan', 'pengelola'), isFalse);
    });
  });

  group('kode & token', () {
    test('kode reservasi', () {
      expect(kodeReservasi(DateTime(2027, 1, 4)), matches(RegExp(r'^RSV-20270104-[2-9A-Z]{4}$')));
    });
    test('token QR 128-bit hex, unik', () {
      final a = tokenQr(), b = tokenQr();
      expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(a, isNot(b));
    });
    test('kode homestay melanjutkan nomor urut provinsi', () {
      expect(kodeHomestay('Bali', ['HS-BLI-0001', 'HS-BLI-0002', 'HS-YOG-0007']), 'HS-BLI-0003');
      expect(kodeHomestay('DI Yogyakarta', []), 'HS-YOG-0001');
    });
  });
}
