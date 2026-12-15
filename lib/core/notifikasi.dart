// UC-04 | WBS 3.3.2 — notifikasi global (SnackBar) yang bisa dipanggil
// dari luar widget tree, mis. oleh mesin sinkronisasi.
import 'package:flutter/material.dart';

import 'theme.dart';

final kunciPesan = GlobalKey<ScaffoldMessengerState>();

void tampilkanPesan(String teks, {bool galat = false, Duration? durasi}) {
  kunciPesan.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(teks),
      backgroundColor: galat ? Warna.merah : Warna.gelap,
      duration: durasi ?? Duration(seconds: galat ? 6 : 3),
    ));
}
