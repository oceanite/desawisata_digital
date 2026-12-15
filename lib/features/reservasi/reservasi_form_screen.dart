// UC-02 / UC-13 | WBS 3.3.2 — catat reservasi (offline penuh).
// Alur: Beranda → [layar 1] form ini → [layar 2] detail reservasi.
// BR-01 kapasitas & BR-02 tanggal divalidasi langsung saat mengisi;
// rincian tarif BR-03 tampil seketika walau tanpa sinyal.
// Pendamping memilih homestay pengelola dampingan → tercatat ATAS NAMA
// pengelola tsb (UC-13).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/reservasi_repo.dart';
import '../../domain/kapasitas.dart';
import '../../domain/tarif.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import 'rincian_tarif_card.dart';

class ReservasiFormScreen extends ConsumerStatefulWidget {
  const ReservasiFormScreen({super.key});

  @override
  ConsumerState<ReservasiFormScreen> createState() => _ReservasiFormScreenState();
}

class _ReservasiFormScreenState extends ConsumerState<ReservasiFormScreen> {
  final _nama = TextEditingController();
  final _hp = TextEditingController();
  String? _homestayId;
  DateTimeRange? _tanggal;
  int _tamu = 2;
  bool _menyimpan = false;
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(bool admin) async {
    final awal = hariIni();
    final r = await showDateRangePicker(
      context: context,
      firstDate: admin ? DateTime(awal.year - 2) : awal,
      lastDate: DateTime(awal.year + 2, 12, 31),
      initialDateRange: _tanggal,
      helpText: 'Pilih tanggal menginap',
      saveText: 'Pilih',
      confirmText: 'Pilih',
      cancelText: 'Batal',
      fieldStartLabelText: 'Check-in',
      fieldEndLabelText: 'Check-out',
    );
    if (r != null) setState(() => _tanggal = r);
  }

  Future<void> _simpan(Profil saya, Homestay hs) async {
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    try {
      final r = await ref.read(reservasiRepoProvider).buat(
            saya: saya,
            homestay: hs,
            checkin: _tanggal!.start,
            checkout: _tanggal!.end,
            tamu: _tamu,
            namaPemesan: _nama.text,
            hpPemesan: _hp.text,
            pemakaian: ref.read(pemakaianProvider).value ?? const [],
            musim: ref.read(periodeMusimProvider),
            persenKomisi: persenKomisi(ref.read(pengaturanProvider).value),
          );
      if (mounted) context.pushReplacement('/reservasi/${r.id}?baru=1');
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final semuaHs = ref.watch(homestaysProvider).value ?? const <Homestay>[];
    final profil = ref.watch(profilMapProvider);
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // Daftar homestay sudah dibatasi RLS; pengelola hanya miliknya sendiri.
    final daftarHs = saya.peran == 'pengelola'
        ? semuaHs.where((h) => h.pengelolaId == saya.id).toList()
        : semuaHs;
    if (_homestayId == null && daftarHs.length == 1) _homestayId = daftarHs.first.id;
    final hs = daftarHs.where((h) => h.id == _homestayId).firstOrNull;

    HasilKapasitas? kap;
    RincianTarif? tarif;
    if (hs != null && _tanggal != null) {
      kap = cekKapasitas(
        kapasitasMaks: hs.kapasitasMaks,
        homestayId: hs.id,
        checkin: _tanggal!.start,
        checkout: _tanggal!.end,
        tamuBaru: _tamu,
        pemakaian: ref.watch(pemakaianProvider).value ?? const [],
      );
      tarif = hitungTarif(
        tarifDasar: hs.tarifDasar,
        checkin: _tanggal!.start,
        checkout: _tanggal!.end,
        musim: ref.watch(periodeMusimProvider),
        persenKomisi: persenKomisi(ref.watch(pengaturanProvider).value),
        adaAgen: saya.peran == 'agen',
      );
    }
    final malamValid = _tanggal != null && _tanggal!.duration.inDays >= 1;
    final bisaSimpan = hs != null && malamValid && (kap?.cukup ?? false) && !_menyimpan;

    return HalamanDasar(
      judul: 'Catat Reservasi',
      body: daftarHs.isEmpty
          ? const KosongInfo(
              ikon: Icons.cottage_outlined,
              teks: 'Belum ada homestay yang bisa dipesan.\nSinkronkan data saat ada sinyal.',
            )
          : ListView(padding: const EdgeInsets.all(16), children: [
              // 1. Homestay
              DropdownButtonFormField<String>(
                initialValue: _homestayId,
                isExpanded: true,
                itemHeight: 64,
                decoration: const InputDecoration(
                    labelText: 'Homestay', prefixIcon: Icon(Icons.cottage_rounded)),
                items: [
                  for (final h in daftarHs)
                    DropdownMenuItem(
                      value: h.id,
                      child: Text(
                        '${h.nama} · ${h.desa}'
                        '${saya.peran == 'pendamping' ? ' · ${profil[h.pengelolaId]?.nama ?? ''}' : ''}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _homestayId = v;
                  _galat = null;
                }),
              ),
              if (hs != null && (saya.peran == 'pendamping' || saya.peran == 'admin')) ...[
                const SizedBox(height: 8),
                KotakPesan(
                  'Dicatat ATAS NAMA pengelola: ${profil[hs.pengelolaId]?.nama ?? hs.pengelolaId}',
                  ikon: Icons.badge_rounded,
                ),
              ],
              const SizedBox(height: 16),

              // 2. Tanggal
              OutlinedButton.icon(
                onPressed: () => _pilihTanggal(saya.peran == 'admin'),
                icon: const Icon(Icons.date_range_rounded),
                style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft, padding: const EdgeInsets.all(16)),
                label: Text(
                  _tanggal == null
                      ? 'Pilih tanggal menginap'
                      : '${tglPendek(_tanggal!.start)} → ${tglPendek(_tanggal!.end)}\n'
                          '${_tanggal!.duration.inDays} malam',
                  style: const TextStyle(fontSize: 17),
                ),
              ),
              if (_tanggal != null && !malamValid) ...[
                const SizedBox(height: 8),
                const KotakPesan('Tanggal check-out harus setelah check-in (minimal 1 malam).',
                    warna: Warna.merah, ikon: Icons.error_rounded),
              ],
              const SizedBox(height: 16),

              // 3. Tamu + BR-01
              Penghitung(
                label: 'Jumlah tamu',
                ikon: Icons.groups_rounded,
                nilai: _tamu,
                min: 1,
                max: hs?.kapasitasMaks ?? 50,
                onUbah: (v) => setState(() => _tamu = v),
              ),
              if (kap != null) ...[
                const SizedBox(height: 8),
                KotakPesan(
                  kap.pesan,
                  warna: kap.cukup ? Warna.hijau : Warna.merah,
                  ikon: kap.cukup ? Icons.check_circle_rounded : Icons.block_rounded,
                ),
              ],
              const SizedBox(height: 16),

              // 4. Pemesan
              TextField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Nama pemesan', prefixIcon: Icon(Icons.person_rounded)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _hp,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'No. HP pemesan (opsional)', prefixIcon: Icon(Icons.phone_rounded)),
              ),

              // 5. Rincian tarif (UC-06)
              if (tarif != null && malamValid) ...[
                const SizedBox(height: 16),
                RincianTarifCard(tarif: tarif, tampilkanKomisi: saya.peran == 'agen'),
              ],
              if (_galat != null) ...[
                const SizedBox(height: 12),
                KotakPesan(_galat!, warna: Warna.merah, ikon: Icons.error_rounded),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: bisaSimpan ? () => _simpan(saya, hs) : null,
                icon: const Icon(Icons.save_rounded),
                label: Text(_menyimpan ? 'Menyimpan…' : 'Simpan Reservasi'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tersimpan di perangkat lebih dulu, lalu terkirim otomatis saat ada sinyal.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ]),
    );
  }
}
