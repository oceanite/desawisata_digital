// UC-12 | WBS 3.3.3 — pemindai QR untuk petugas mutu (mobile_scanner).
// Bila kamera tidak tersedia / QR rusak, token bisa diketik manual.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/notifikasi.dart';
import '../../domain/qr.dart';
import '../../widgets/halaman_dasar.dart';

class PindaiScreen extends StatefulWidget {
  const PindaiScreen({super.key});

  @override
  State<PindaiScreen> createState() => _PindaiScreenState();
}

class _PindaiScreenState extends State<PindaiScreen> {
  final _kamera = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _sibuk = false;

  @override
  void dispose() {
    _kamera.dispose();
    super.dispose();
  }

  Future<void> _buka(String token) async {
    _sibuk = true;
    await _kamera.stop();
    if (!mounted) return;
    await context.push('/pindai/hasil?t=${Uri.encodeQueryComponent(token)}');
    _sibuk = false;
    if (mounted) await _kamera.start();
  }

  void _terdeteksi(BarcodeCapture c) {
    if (_sibuk) return;
    for (final b in c.barcodes) {
      final token = ekstrakToken(b.rawValue);
      if (token != null) {
        _buka(token);
        return;
      }
    }
    tampilkanPesan('QR ini bukan QR reservasi DesaWisata', galat: true);
  }

  Future<void> _ketikManual() async {
    final ctl = TextEditingController();
    final teks = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ketik kode QR'),
        content: TextField(
          controller: ctl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Token / tautan verifikasi'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, ctl.text), child: const Text('Periksa')),
        ],
      ),
    );
    final token = ekstrakToken(teks);
    if (teks == null) return;
    if (token == null) {
      tampilkanPesan('Format kode tidak dikenali', galat: true);
    } else {
      await _buka(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HalamanDasar(
      judul: 'Pindai QR',
      body: Column(children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            MobileScanner(
              controller: _kamera,
              onDetect: _terdeteksi,
              errorBuilder: (c, e) => KosongInfo(
                ikon: Icons.no_photography_rounded,
                teks: 'Kamera tidak bisa dibuka (${e.errorCode.name}).\n'
                    'Izinkan akses kamera, atau ketik kode secara manual.',
              ),
            ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Text(
                'Arahkan kamera ke QR reservasi tamu',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 6)]),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _kamera.toggleTorch(),
                icon: const Icon(Icons.flashlight_on_rounded),
                label: const Text('Senter'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _ketikManual,
                icon: const Icon(Icons.keyboard_rounded),
                label: const Text('Ketik kode'),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
