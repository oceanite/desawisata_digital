// UC-12 | WBS 3.3.3 — QR per reservasi (dibuat offline dari token acak).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/env.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../domain/qr.dart';

class QrReservasiCard extends StatelessWidget {
  const QrReservasiCard({super.key, required this.token, required this.kode});
  final String token;
  final String kode;

  @override
  Widget build(BuildContext context) {
    final isi = isiQr(token, Env.verifyUrl);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text('QR Reservasi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'Tunjukkan ke tamu atau petugas mutu. Tidak memuat nama/no. HP pemesan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 14),
          ),
          const SizedBox(height: 12),
          QrImageView(
            data: isi,
            size: 220,
            backgroundColor: Colors.white,
            errorCorrectionLevel: QrErrorCorrectLevel.M,
            semanticsLabel: 'QR reservasi $kode',
            eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Warna.gelap),
            dataModuleStyle:
                const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Warna.gelap),
          ),
          Text(kode, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
          if (Env.verifyUrl.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.link_rounded),
              label: const Text('Salin tautan verifikasi'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: isi));
                tampilkanPesan('Tautan disalin — bisa dikirim ke tamu lewat WhatsApp/SMS');
              },
            ),
        ]),
      ),
    );
  }
}
