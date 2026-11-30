
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================
// 3. AMBIL DATA DASHBOARD
// ============================================================

Future<Map<String, dynamic>> _ambilIdentitasGuru() async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user == null) {
    throw Exception('Guru belum login.');
  }

  final dataGuru = await supabase
      .from('guru')
      .select()
      .eq('id_guru', user.id)
      .maybeSingle();

  if (dataGuru == null) {
    throw Exception('Identitas guru tidak ditemukan.');
  }

  return Map<String, dynamic>.from(dataGuru);
}

Future<Map<String, dynamic>> _ambilDataDashboard() async {
  final supabase = Supabase.instance.client;

  try {
    // ========================================================
    // AMBIL IDENTITAS GURU YANG SEDANG LOGIN
    // ========================================================

    final guru = await _ambilIdentitasGuru();

    if (guru.isEmpty || guru['id_guru'] == null) {
      throw Exception('Identitas guru tidak ditemukan.');
    }

    final String idGuru = guru['id_guru'].toString();

    // ========================================================
    // AMBIL PENGAJUAN YANG DITUGASKAN KEPADA GURU
    // ========================================================

    final List<dynamic> dataPengajuan = await supabase
        .from('pengajuan_bakat')
        .select(
          'id_siswa, id_bakat, id_guru, tanggal_pengajuan',
        )
        .eq('id_guru', idGuru)
        .order('tanggal_pengajuan', ascending: false);

    // ========================================================
    // KUMPULKAN ID SISWA DAN ID BAKAT
    // ========================================================

    final Set<String> idSiswaSet = {};
    final Set<String> idBakatSet = {};

    for (final item in dataPengajuan) {
      final idSiswa = item['id_siswa']?.toString();
      final idBakat = item['id_bakat']?.toString();

      if (idSiswa != null && idSiswa.isNotEmpty) {
        idSiswaSet.add(idSiswa);
      }

      if (idBakat != null && idBakat.isNotEmpty) {
        idBakatSet.add(idBakat);
      }
    }

    // ========================================================
    // AMBIL DATA SISWA
    // ========================================================

    List<dynamic> dataSiswa = [];

    if (idSiswaSet.isNotEmpty) {
      dataSiswa = await supabase
          .from('siswa')
          .select(
            'id_siswa, nama_siswa, kelas, foto_profil',
          )
          .inFilter(
            'id_siswa',
            idSiswaSet.toList(),
          );
    }

    // ========================================================
    // AMBIL DATA BAKAT
    // ========================================================

    List<dynamic> dataBakat = [];

    if (idBakatSet.isNotEmpty) {
      dataBakat = await supabase
          .from('bakat')
          .select(
            'id_bakat, nama_bakat',
          )
          .inFilter(
            'id_bakat',
            idBakatSet.toList(),
          );
    }

    // ========================================================
    // MAPPING DATA SISWA
    // ========================================================

    final Map<String, Map<String, dynamic>> siswaMap = {};

    for (final item in dataSiswa) {
      final siswa = Map<String, dynamic>.from(item);

      final id = siswa['id_siswa']?.toString();

      if (id != null && id.isNotEmpty) {
        siswaMap[id] = siswa;
      }
    }

    // ========================================================
    // MAPPING DATA BAKAT
    // ========================================================

    final Map<String, Map<String, dynamic>> bakatMap = {};

    for (final item in dataBakat) {
      final bakat = Map<String, dynamic>.from(item);

      final id = bakat['id_bakat']?.toString();

      if (id != null && id.isNotEmpty) {
        bakatMap[id] = bakat;
      }
    }

    // ========================================================
    // DAFTAR SISWA UNTUK DIALOG TOTAL SISWA
    // ========================================================

    final List<Map<String, dynamic>> daftarSiswa = [];

    for (final idSiswa in idSiswaSet) {
      final siswa = siswaMap[idSiswa];

      if (siswa != null) {
        daftarSiswa.add(siswa);
      }
    }

    // ========================================================
    // DAFTAR BAKAT UNTUK DIALOG BAKAT AKTIF
    // ========================================================

    final List<Map<String, dynamic>> daftarBakat = [];

    for (final idBakat in idBakatSet) {
      final bakat = bakatMap[idBakat];

      if (bakat != null) {
        daftarBakat.add(bakat);
      }
    }

    // ========================================================
    // POTENSI TERBARU
    // SATU SISWA HANYA DITAMPILKAN SATU KALI
    // ========================================================

    final List<Map<String, dynamic>> potensiTerbaru = [];

    final Set<String> siswaSudahDitampilkan = {};

    for (final pengajuan in dataPengajuan) {
      final idSiswa = pengajuan['id_siswa']?.toString();
      final idBakat = pengajuan['id_bakat']?.toString();

      if (idSiswa == null ||
          idSiswa.isEmpty ||
          idBakat == null ||
          idBakat.isEmpty) {
        continue;
      }

      // Hindari siswa yang sama muncul berulang kali.
      if (siswaSudahDitampilkan.contains(idSiswa)) {
        continue;
      }

      final siswa = siswaMap[idSiswa];
      final bakat = bakatMap[idBakat];

      if (siswa == null || bakat == null) {
        continue;
      }

      siswaSudahDitampilkan.add(idSiswa);

      potensiTerbaru.add({
        'id_siswa': siswa['id_siswa'],
        'nama_siswa': siswa['nama_siswa'] ?? '-',
        'kelas': siswa['kelas'] ?? '-',
        'foto_profil': siswa['foto_profil'],
        'nama_bakat': bakat['nama_bakat'] ?? '-',
      });

      // Maksimal 3 siswa terbaru.
      if (potensiTerbaru.length == 3) {
        break;
      }
    }

    // ========================================================
    // AMBIL KEGIATAN GURU
    // ========================================================

    final List<dynamic> dataKegiatan = await supabase
        .from('jadwal_kegiatan')
        .select('id_jadwal')
        .eq('id_guru', idGuru);

    // ========================================================
    // KEMBALIKAN DATA DASHBOARD
    // ========================================================

    return {
      'totalSiswa': daftarSiswa.length,
      'totalBakat': daftarBakat.length,
      'totalKegiatan': dataKegiatan.length,

      'daftarSiswa': daftarSiswa,
      'daftarBakat': daftarBakat,
      'potensiTerbaru': potensiTerbaru,
    };
  } catch (e, stackTrace) {
    print('================================');
    print('GAGAL MENGAMBIL DATA DASHBOARD');
    print('Error: $e');
    print('StackTrace: $stackTrace');
    print('================================');

    rethrow;
  }
}
