// Format tampilan berbahasa Indonesia.
import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
final _tglPanjang = DateFormat('EEEE, d MMM yyyy', 'id_ID');
final _tglPendek = DateFormat('d MMM yyyy', 'id_ID');
final _jam = DateFormat('d MMM yyyy HH:mm', 'id_ID');
final _iso = DateFormat('yyyy-MM-dd');

String rupiah(num n) => _rupiah.format(n);
String tglPanjang(DateTime d) => _tglPanjang.format(d);
String tglPendek(DateTime d) => _tglPendek.format(d);
String waktu(DateTime d) => _jam.format(d.toLocal());

/// 'YYYY-MM-DD' (format kolom date PostgreSQL).
String tglIso(DateTime d) => _iso.format(d);
DateTime dariIso(String s) => DateTime.parse(s);

/// Tanggal hari ini tanpa jam.
DateTime hariIni() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}
