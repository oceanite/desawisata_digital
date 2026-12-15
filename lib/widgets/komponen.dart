// WBS 3.3.1 — komponen UI bersama: tombol besar, angka +/−, chip status,
// baris info, dialog. Dirancang untuk literasi digital beragam.
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../domain/status.dart';

/// Pemilih angka dengan tombol − / + besar (jumlah tamu, kamar, dll.).
class Penghitung extends StatelessWidget {
  const Penghitung({
    super.key,
    required this.label,
    required this.nilai,
    required this.onUbah,
    this.min = 0,
    this.max = 999,
    this.ikon,
  });

  final String label;
  final int nilai;
  final ValueChanged<int> onUbah;
  final int min;
  final int max;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    Widget tombol(IconData i, int ke, String tip) => IconButton.filledTonal(
          tooltip: tip,
          iconSize: 32,
          style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
          onPressed: ke < min || ke > max ? null : () => onUbah(ke),
          icon: Icon(i),
        );
    return InputDecorator(
      decoration: InputDecoration(labelText: label, prefixIcon: ikon == null ? null : Icon(ikon)),
      child: Row(children: [
        tombol(Icons.remove_rounded, nilai - 1, 'Kurangi'),
        Expanded(
          child: Text('$nilai',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        ),
        tombol(Icons.add_rounded, nilai + 1, 'Tambah'),
      ]),
    );
  }
}

Color warnaStatus(String status) => switch (status) {
      'dipesan' => Warna.primary,
      'check_in' => Warna.hijau,
      'check_out' => Colors.blueGrey,
      'dibatalkan' => Colors.grey,
      'perlu_tinjau' => Warna.kuning,
      'diajukan' => Warna.primary,
      'disetujui' => Warna.hijau,
      'dibayar' => Colors.blueGrey,
      'ditolak' => Warna.merah,
      'sesuai' => Warna.hijau, // UC-11
      'tidak_sesuai' => Warna.merah,
      _ => Colors.grey,
    };

class ChipStatus extends StatelessWidget {
  const ChipStatus(this.status, {super.key, this.label});
  final String status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final w = warnaStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: w.withValues(alpha: 0.12),
        border: Border.all(color: w),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label ?? labelStatusReservasi[status] ?? status,
          style: TextStyle(color: w == Warna.kuning ? Colors.brown : w, fontWeight: FontWeight.w700)),
    );
  }
}

class BarisInfo extends StatelessWidget {
  const BarisInfo(this.label, this.nilai, {super.key, this.tebal = false, this.ikon});
  final String label;
  final String nilai;
  final bool tebal;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    final gaya = TextStyle(fontSize: tebal ? 18 : 16, fontWeight: tebal ? FontWeight.bold : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (ikon != null) ...[Icon(ikon, size: 22, color: Warna.primary), const SizedBox(width: 8)],
        Expanded(flex: 5, child: Text(label, style: gaya.copyWith(color: Colors.black54))),
        Expanded(flex: 6, child: Text(nilai, textAlign: TextAlign.right, style: gaya)),
      ]),
    );
  }
}

class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key});
  final String teks;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        child: Text(teks, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Warna.gelap)),
      );
}

/// Kotak pesan berwarna (info / peringatan / galat).
class KotakPesan extends StatelessWidget {
  const KotakPesan(this.teks, {super.key, this.warna = Warna.primary, this.ikon = Icons.info_rounded});
  final String teks;
  final Color warna;
  final IconData ikon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: warna.withValues(alpha: 0.1),
          border: Border.all(color: warna.withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(ikon, color: warna == Warna.kuning ? Colors.brown : warna),
          const SizedBox(width: 10),
          Expanded(child: Text(teks, style: const TextStyle(fontSize: 16))),
        ]),
      );
}

Future<bool> konfirmasi(BuildContext context,
    {required String judul, required String isi, String ya = 'Ya', bool bahaya = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(judul),
      content: Text(isi, style: const TextStyle(fontSize: 17)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(
          style: bahaya ? FilledButton.styleFrom(backgroundColor: Warna.merah) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(ya),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Dialog meminta angka dengan Penghitung (mis. jumlah tamu datang).
Future<int?> mintaAngka(BuildContext context,
    {required String judul, required String label, required int awal, String? catatan, int min = 0, int max = 99}) {
  var nilai = awal;
  return showDialog<int>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(judul),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          if (catatan != null) ...[Text(catatan, style: const TextStyle(fontSize: 16)), const SizedBox(height: 16)],
          Penghitung(label: label, nilai: nilai, min: min, max: max, onUbah: (v) => setState(() => nilai = v)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, nilai), child: const Text('Simpan')),
        ],
      ),
    ),
  );
}
