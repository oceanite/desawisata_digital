// UC-03 | WBS 3.3.2 — BR-04 mesin status reservasi di klien (cermin
// trigger server; server tetap penentu akhir).
//   dipesan → check_in → check_out
//   dipesan → dibatalkan
//   perlu_tinjau → dipesan | dibatalkan   (admin)

const labelStatusReservasi = {
  'dipesan': 'Dipesan',
  'check_in': 'Menginap',
  'check_out': 'Selesai',
  'dibatalkan': 'Dibatalkan',
  'perlu_tinjau': 'Perlu ditinjau',
};

bool transisiSah(String dari, String ke, String peran) {
  if (dari == 'dipesan') return ke == 'check_in' || ke == 'dibatalkan';
  if (dari == 'check_in') return ke == 'check_out';
  if (dari == 'perlu_tinjau') return peran == 'admin' && (ke == 'dipesan' || ke == 'dibatalkan');
  return false;
}

/// Peran yang boleh mengubah status reservasi (RLS reservasi_update).
const peranPengubahReservasi = {'pengelola', 'pendamping', 'admin'};
