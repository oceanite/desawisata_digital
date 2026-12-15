// UC-04 | WBS 3.3.8 — PostgREST tiruan (in-memory) untuk menguji mesin
// sinkronisasi dengan SupabaseClient ASLI lewat http.Client kustom.
// Meniru: upsert ignore-duplicates, PATCH ?id=eq, GET dengan filter
// or(updated_at,id) + order + limit, RPC okupansi, galat PostgREST
// (400 + {code,message}), jaringan putus (SocketException), dan unggah
// Storage (POST /storage/v1/object/<bucket>/<path>, UC-11).
// Aturan server (BR-04, BR-07) diemulasikan seperlunya oleh [aturan].
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class GalatServer implements Exception {
  GalatServer(this.code, this.message);
  final String code;
  final String message;
}

typedef Aturan = Map<String, dynamic> Function(
    FakePostgrest server, String tabel, Map<String, dynamic>? lama, Map<String, dynamic> baru);

class FakePostgrest {
  FakePostgrest({this.aturan});

  final Map<String, Map<String, Map<String, dynamic>>> tabel = {};
  Aturan? aturan;
  bool online = true;

  /// Proses permintaan berikutnya di server, tetapi "hilangkan" responsnya
  /// (meniru sinyal putus tepat setelah server menerima data).
  bool hilangkanResponsBerikutnya = false;
  int jumlahPermintaan = 0;
  int _tik = 0;

  /// Objek Storage: 'bucket/path' → isi badan permintaan (multipart).
  final Map<String, List<int>> objek = {};

  /// Tolak unggahan Storage (meniru kebijakan RLS storage.objects).
  bool tolakStorage = false;

  /// RPC tambahan: nama fungsi → jawaban dari parameter (lempar GalatServer
  /// untuk meniru penolakan, mis. 42501 non-admin).
  final Map<String, Object? Function(Map<String, dynamic> params)> rpc = {};

  /// Parameter RPC terakhir per fungsi (untuk diperiksa tes).
  final Map<String, Map<String, dynamic>> parameterRpc = {};

  /// Kueri GET terakhir per tabel (query string apa adanya).
  final Map<String, Map<String, String>> kueriTerakhir = {};

  String sekarang() {
    _tik++;
    final t = DateTime.utc(2027, 1, 1).add(Duration(microseconds: _tik));
    return t.toIso8601String().replaceFirst('Z', '+00:00');
  }

  Map<String, Map<String, dynamic>> t(String nama) => tabel.putIfAbsent(nama, () => {});

  /// Isi data server langsung (seperti seed), dengan updated_at server.
  void seed(String nama, Map<String, dynamic> row, {String? updatedAt}) {
    final ts = updatedAt ?? sekarang();
    t(nama)[row['id'] as String] = {'created_at': ts, ...row, 'updated_at': ts};
  }

  http.Client get client => MockClient(_tangani);

  Future<http.Response> _tangani(http.Request req) async {
    if (!online) throw const SocketException('Network is unreachable');
    jumlahPermintaan++;
    final res = _proses(req);
    if (hilangkanResponsBerikutnya) {
      hilangkanResponsBerikutnya = false;
      throw const SocketException('Connection reset by peer');
    }
    return res;
  }

  http.Request? _req;

  http.Response _json(int status, Object? body) => http.Response(
        body == null ? '' : jsonEncode(body),
        status,
        request: _req,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  http.Response _proses(http.Request req) {
    _req = req;
    final seg = req.url.pathSegments; // rest, v1, <tabel> | rpc, <fn>
    final q = req.url.queryParameters;
    try {
      if (seg.first == 'storage') return _storage(req, seg.sublist(3));
      if (seg[2] == 'rpc') return _rpc(seg[3], req.body.isEmpty ? const {} : (jsonDecode(req.body) as Map<String, dynamic>?) ?? const {});
      final nama = seg[2];
      switch (req.method) {
        case 'POST':
          final body = jsonDecode(req.body);
          final rows = body is List ? body.cast<Map<String, dynamic>>() : [body as Map<String, dynamic>];
          final abaikanDuplikat = (req.headers['Prefer'] ?? req.headers['prefer'] ?? '')
              .contains('ignore-duplicates');
          for (final r in rows) {
            final id = r['id'] as String;
            if (t(nama).containsKey(id)) {
              if (abaikanDuplikat) continue;
              throw GalatServer('23505', 'duplicate key value violates unique constraint');
            }
            var baru = Map<String, dynamic>.from(r);
            baru = aturan?.call(this, nama, null, baru) ?? baru;
            final ts = sekarang();
            t(nama)[id] = {...baru, 'created_at': baru['created_at'] ?? ts, 'updated_at': ts};
          }
          return _json(201, null);
        case 'PATCH':
          final id = q['id']!.substring(3); // eq.<id>
          final lama = t(nama)[id];
          if (lama == null) return _json(200, <Object>[]);
          var baru = {...lama, ...jsonDecode(req.body) as Map<String, dynamic>};
          baru = aturan?.call(this, nama, lama, baru) ?? baru;
          t(nama)[id] = {...baru, 'updated_at': sekarang()};
          return _json(200, [
            {'id': id}
          ]);
        case 'DELETE':
          t(nama).remove(q['id']!.substring(3));
          return _json(204, null);
        case 'GET':
          kueriTerakhir[nama] = q;
          var rows = t(nama).values.toList();
          for (final e in q.entries) {
            if (const {'or', 'order', 'limit', 'offset', 'select'}.contains(e.key)) continue;
            if (!e.value.startsWith('eq.')) continue;
            rows = rows.where((r) => '${r[e.key]}' == e.value.substring(3)).toList();
          }
          final order = q['order'];
          if (order != null && q['or'] == null && !order.startsWith('updated_at')) {
            // mis. "waktu.desc.nullslast,id.desc.nullslast"
            final kunci = [
              for (final o in order.split(','))
                (kolom: o.split('.')[0], turun: o.split('.').contains('desc'))
            ];
            rows.sort((a, b) {
              for (final k in kunci) {
                final x = a[k.kolom], y = b[k.kolom];
                final c = x is num && y is num ? x.compareTo(y) : '$x'.compareTo('$y');
                if (c != 0) return k.turun ? -c : c;
              }
              return 0;
            });
            final offset = int.tryParse(q['offset'] ?? '') ?? 0;
            final lim = int.tryParse(q['limit'] ?? '');
            rows = rows.skip(offset).take(lim ?? rows.length).toList();
            return _json(200, rows);
          }
          final or = q['or'];
          if (or != null) {
            final m = RegExp(r'updated_at\.gt\."([^"]+)",and\(updated_at\.eq\."([^"]+)",id\.gt\.([^)]+)\)')
                .firstMatch(or)!;
            final ts = m[1]!, id = m[3]!;
            rows = rows
                .where((r) =>
                    (r['updated_at'] as String).compareTo(ts) > 0 ||
                    (r['updated_at'] == ts && (r['id'] as String).compareTo(id) > 0))
                .toList();
          }
          rows.sort((a, b) {
            final c = (a['updated_at'] as String).compareTo(b['updated_at'] as String);
            return c != 0 ? c : (a['id'] as String).compareTo(b['id'] as String);
          });
          final limit = int.tryParse(q['limit'] ?? '');
          if (limit != null && rows.length > limit) rows = rows.sublist(0, limit);
          return _json(200, rows);
      }
      return _json(405, {'code': 'PGRST000', 'message': 'method'});
    } on GalatServer catch (e) {
      return _json(400, {'code': e.code, 'message': e.message, 'details': null, 'hint': null});
    }
  }

  http.Response _storage(http.Request req, List<String> bucketDanPath) {
    if (req.method != 'POST' && req.method != 'PUT') {
      return _json(405, {'statusCode': '405', 'error': 'Method', 'message': 'method'});
    }
    if (tolakStorage) {
      return _json(403, {
        'statusCode': '403',
        'error': 'Unauthorized',
        'message': 'new row violates row-level security policy',
      });
    }
    final kunci = bucketDanPath.join('/');
    objek[kunci] = req.bodyBytes;
    return _json(200, {'Key': kunci, 'Id': kunci});
  }

  http.Response _rpc(String fn, Map<String, dynamic> params) {
    parameterRpc[fn] = params;
    final f = rpc[fn];
    if (f != null) return _json(200, f(params));
    if (fn != 'okupansi') return _json(404, {'code': 'PGRST202', 'message': 'not found'});
    return _json(200, [
      for (final r in t('reservasi').values)
        if (['dipesan', 'check_in', 'perlu_tinjau'].contains(r['status']))
          {
            'id': r['id'],
            'homestay_id': r['homestay_id'],
            'tgl_checkin': r['tgl_checkin'],
            'tgl_checkout': r['tgl_checkout'],
            'jumlah_tamu_dipesan': r['jumlah_tamu_dipesan'],
            'status': r['status'],
          }
    ]);
  }
}

/// Emulasi trigger server yang relevan untuk uji sinkronisasi.
Map<String, dynamic> aturanDesaWisata(
    FakePostgrest s, String tabel, Map<String, dynamic>? lama, Map<String, dynamic> baru) {
  if (tabel == 'pembayaran') return _aturanPembayaran(s, lama, baru);
  if (tabel != 'reservasi') return baru;
  if (lama == null) {
    // BR-07: konflik kapasitas → perlu_tinjau
    final hs = s.t('homestays')[baru['homestay_id']]!;
    final terisi = s.t('reservasi').values.where((r) =>
        r['homestay_id'] == baru['homestay_id'] &&
        ['dipesan', 'check_in', 'perlu_tinjau'].contains(r['status']) &&
        (r['tgl_checkin'] as String).compareTo(baru['tgl_checkout'] as String) < 0 &&
        (r['tgl_checkout'] as String).compareTo(baru['tgl_checkin'] as String) > 0);
    final jumlah = terisi.fold<int>(0, (a, r) => a + (r['jumlah_tamu_dipesan'] as int));
    if (jumlah + (baru['jumlah_tamu_dipesan'] as int) > (hs['kapasitas_maks'] as int)) {
      return {...baru, 'status': 'perlu_tinjau'};
    }
    return baru;
  }
  // BR-04
  final dari = lama['status'], ke = baru['status'];
  final sah = dari == ke ||
      (dari == 'dipesan' && (ke == 'check_in' || ke == 'dibatalkan')) ||
      (dari == 'check_in' && ke == 'check_out');
  if (!sah) throw GalatServer('P0001', 'BR-04: transisi status $dari → $ke tidak sah');
  return baru;
}

/// BR-05 (pembayaran_sebelum_insert/update), tanpa pembedaan peran.
Map<String, dynamic> _aturanPembayaran(FakePostgrest s, Map<String, dynamic>? lama, Map<String, dynamic> baru) {
  final ts = s.sekarang();
  if (lama == null) {
    if (s.t('pembayaran').values.any((p) => p['reservasi_id'] == baru['reservasi_id'])) {
      throw GalatServer('23505', 'duplicate key value violates unique constraint "pembayaran_reservasi_id_key"');
    }
    final r = s.t('reservasi')[baru['reservasi_id']];
    if (r == null) throw GalatServer('P0001', 'Reservasi tidak ditemukan');
    if (r['status'] != 'check_out') {
      throw GalatServer('P0001', 'BR-05: pencairan hanya bisa diajukan setelah check-out (status reservasi: ${r['status']})');
    }
    return {
      ...baru, 'jumlah': r['bagian_pengelola'], 'status': 'diajukan', 'diajukan_at': ts,
      'disetujui_at': null, 'disetujui_oleh': null, 'dibayar_at': null, 'alasan_tolak': null,
    };
  }
  final dari = lama['status'], ke = baru['status'];
  final hasil = {
    ...baru,
    for (final k in ['jumlah', 'diajukan_at', 'disetujui_at', 'disetujui_oleh', 'dibayar_at']) k: lama[k],
  };
  if (dari == ke) return {...hasil, 'alasan_tolak': lama['alasan_tolak']};
  switch ((dari, ke)) {
    case ('diajukan', 'disetujui'):
      return {...hasil, 'disetujui_at': ts, 'disetujui_oleh': 'server', 'alasan_tolak': null};
    case ('disetujui', 'dibayar'):
      return {...hasil, 'dibayar_at': ts};
    case ('diajukan', 'ditolak'):
      if ((baru['alasan_tolak'] as String? ?? '').trim().isEmpty) {
        throw GalatServer('P0001', 'BR-05: alasan penolakan wajib diisi');
      }
      return hasil;
    case ('ditolak', 'diajukan'):
      return {...hasil, 'diajukan_at': ts, 'disetujui_at': null, 'disetujui_oleh': null, 'alasan_tolak': null};
  }
  throw GalatServer('P0001', 'BR-05: transisi pembayaran $dari → $ke tidak sah');
}
