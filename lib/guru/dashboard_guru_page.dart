import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardGuruPage extends StatefulWidget {
  const DashboardGuruPage({super.key});

  @override
  State<DashboardGuruPage> createState() => _DashboardGuruPageState();
}

class _DashboardGuruPageState extends State<DashboardGuruPage> {
  // ============================================================
  // WARNA TEMA
  // ============================================================

  static const Color purple = Color(0xFF7062F5);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color yellow = Color(0xFFFFC857);
  static const Color lightPurple = Color(0xFFB8A5FF);

  int _currentIndex = 0;

  late Future<String> _namaGuruFuture;
  late Future<Map<String, dynamic>> _dashboardFuture;

  @override
  void initState() {
    super.initState();

    _namaGuruFuture = _ambilNamaGuru();
    _dashboardFuture = _ambilDataDashboard();
  }

  // ============================================================
  // 1. AMBIL IDENTITAS GURU
  // ============================================================

  Future<Map<String, dynamic>> _ambilIdentitasGuru() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final guru = await supabase
        .from('guru')
        .select('id_guru, nama_guru')
        .eq('user_id', user.id)
        .maybeSingle();

    if (guru == null) {
      throw Exception('Data guru tidak ditemukan.');
    }

    return Map<String, dynamic>.from(guru);
  }

  // ============================================================
  // 2. AMBIL NAMA GURU
  // ============================================================

  Future<String> _ambilNamaGuru() async {
    try {
      final guru = await _ambilIdentitasGuru();

      return guru['nama_guru']?.toString() ?? 'Guru';
    } catch (e) {
      debugPrint('Gagal mengambil nama guru: $e');
      return 'Guru';
    }
  }

  // ============================================================
  // 3. AMBIL DATA DASHBOARD
  // ============================================================

  Future<Map<String, dynamic>> _ambilDataDashboard() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    try {
<<<<<<< HEAD
      // 1. Ambil bidang keahlian guru yang login
      String deskripsiGuru = '';
      if (user != null) {
        final dataGuru = await supabase
            .from('guru')
            .select('deskripsi')
            .eq('user_id', user.id)
            .maybeSingle();
        deskripsiGuru =
            (dataGuru?['deskripsi'] ?? '').toString().toLowerCase().trim();
      }

      final List<String> listKeahlian = deskripsiGuru.isEmpty
          ? []
          : deskripsiGuru
              .split(',')
              .map((e) => e.trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toList();

      bool isCocok(String namaBakat, String kategori) {
        if (listKeahlian.isEmpty) return true;
        final namaLower = namaBakat.toLowerCase();
        final katLower = kategori.toLowerCase();

        for (final k in listKeahlian) {
          if (katLower.contains(k) ||
              k.contains(katLower) ||
              namaLower.contains(k) ||
              k.contains(namaLower)) {
            return true;
          }
          if (k.contains('seni')) {
            if (katLower.contains('seni') ||
                katLower.contains('musik') ||
                namaLower.contains('nyanyi') ||
                namaLower.contains('tari') ||
                namaLower.contains('menari') ||
                namaLower.contains('gambar') ||
                namaLower.contains('lukis') ||
                namaLower.contains('alat musik') ||
                namaLower.contains('dance') ||
                namaLower.contains('teater') ||
                namaLower.contains('desain')) {
              return true;
            }
          }
          if (k.contains('sains') || k.contains('ipa')) {
            if (katLower.contains('sains') ||
                katLower.contains('ipa') ||
                namaLower.contains('kimia') ||
                namaLower.contains('biologi') ||
                namaLower.contains('fisika') ||
                namaLower.contains('karya ilmiah')) {
              return true;
            }
          }
          if (k.contains('teknologi') ||
              k.contains('komputer') ||
              k.contains('it')) {
            if (katLower.contains('teknologi') ||
                namaLower.contains('web') ||
                namaLower.contains('coding') ||
                namaLower.contains('rpl')) {
              return true;
            }
          }
          if (k.contains('matematika')) {
            if (katLower.contains('matematika') ||
                namaLower.contains('matematika')) {
              return true;
            }
          }
          if (k.contains('bahasa')) {
            if (katLower.contains('bahasa') ||
                namaLower.contains('mandarin') ||
                namaLower.contains('inggris')) {
              return true;
            }
          }
        }
        return false;
      }

      final dataSiswa = await supabase
          .from('siswa')
          .select('id_siswa, nama_siswa, kelas, foto_profil');

      final dataBakat = await supabase
          .from('bakat')
          .select('id_bakat, nama_bakat, kategori');

      final dataKegiatan = await supabase
          .from('jadwal_kegiatan')
          .select('id_jadwal');
=======
      // Ambil guru yang sedang login
      final guru = await _ambilIdentitasGuru();
      final idGuru = guru['id_guru'];
>>>>>>> bbd06dc (update codingan)

      // Ambil pengajuan yang ditugaskan kepada guru
      final dataPengajuan = await supabase
          .from('pengajuan_bakat')
          .select(
            'id_siswa, id_bakat, id_guru, tanggal_pengajuan',
          )
          .eq('id_guru', idGuru)
          .order('tanggal_pengajuan', ascending: false);

      // Mengumpulkan ID siswa dan ID bakat
      final Set<String> idSiswaSet = {};
      final Set<String> idBakatSet = {};

      for (final pengajuan in dataPengajuan) {
        final idSiswa = pengajuan['id_siswa']?.toString();
        final idBakat = pengajuan['id_bakat']?.toString();

        if (idSiswa != null) {
          idSiswaSet.add(idSiswa);
        }

        if (idBakat != null) {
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
            .inFilter('id_siswa', idSiswaSet.toList());
      }

      // ========================================================
      // AMBIL DATA BAKAT
      // ========================================================

      List<dynamic> dataBakat = [];

      if (idBakatSet.isNotEmpty) {
        dataBakat = await supabase
            .from('bakat')
            .select('id_bakat, nama_bakat')
            .inFilter('id_bakat', idBakatSet.toList());
      }

      // ========================================================
      // MAPPING DATA SISWA
      // ========================================================

      final Map<String, Map<String, dynamic>> siswaMap = {};

      for (final siswa in dataSiswa) {
        siswaMap[siswa['id_siswa'].toString()] =
            Map<String, dynamic>.from(siswa);
      }

      // ========================================================
      // MAPPING DATA BAKAT
      // ========================================================

      final Map<String, Map<String, dynamic>> bakatMap = {};

      for (final bakat in dataBakat) {
        bakatMap[bakat['id_bakat'].toString()] =
            Map<String, dynamic>.from(bakat);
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
      // ========================================================

      final List<Map<String, dynamic>> potensiTerbaru = [];
      final Set<String> idSiswaSesuaiKeahlian = {};

      final Set<String> siswaSudahDitampilkan = {};

      for (final pengajuan in dataPengajuan) {
        final idSiswa = pengajuan['id_siswa']?.toString();
        final idBakat = pengajuan['id_bakat']?.toString();

        if (idSiswa == null || idBakat == null) {
          continue;
        }

        final siswa = siswaMap[idSiswa];
        final bakat = bakatMap[idBakat];

<<<<<<< HEAD
        if (siswa != null && bakat != null) {
          final namaBakat = (bakat['nama_bakat'] ?? '').toString();
          final kategoriBakat = (bakat['kategori'] ?? '').toString();

          if (isCocok(namaBakat, kategoriBakat)) {
            idSiswaSesuaiKeahlian.add(idSiswa ?? '');
            if (potensiTerbaru.length < 3) {
              potensiTerbaru.add({
                'id_siswa': siswa['id_siswa'],
                'nama_siswa': siswa['nama_siswa'] ?? '-',
                'kelas': siswa['kelas'] ?? '-',
                'foto_profil': siswa['foto_profil'],
                'nama_bakat': namaBakat.isEmpty ? '-' : namaBakat,
              });
            }
          }
        }
      }

      // Fallback: Jika tidak ada siswa yang cocok dengan bidang guru,
      // tampilkan potensi siswa terbaru agar dashboard tidak kosong.
      if (potensiTerbaru.isEmpty) {
        for (final pengajuan in dataPengajuan) {
          final idSiswa = pengajuan['id_siswa']?.toString();
          final idBakat = pengajuan['id_bakat']?.toString();

          final siswa = siswaMap[idSiswa];
          final bakat = bakatMap[idBakat];

          if (siswa != null && bakat != null) {
            final namaBakat = (bakat['nama_bakat'] ?? '').toString();
            potensiTerbaru.add({
              'id_siswa': siswa['id_siswa'],
              'nama_siswa': siswa['nama_siswa'] ?? '-',
              'kelas': siswa['kelas'] ?? '-',
              'foto_profil': siswa['foto_profil'],
              'nama_bakat': namaBakat.isEmpty ? '-' : namaBakat,
            });
            if (potensiTerbaru.length == 3) break;
          }
        }
      }

      final totalSiswaTampil = idSiswaSesuaiKeahlian.isNotEmpty
          ? idSiswaSesuaiKeahlian.length
          : dataSiswa.length;

      return {
        'totalSiswa': totalSiswaTampil,
        'totalBakat': dataBakat.length,
        'totalKegiatan': dataKegiatan.length,
=======
        if (siswa == null || bakat == null) {
          continue;
        }

        // Satu siswa hanya ditampilkan sekali
        if (siswaSudahDitampilkan.contains(idSiswa)) {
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

        if (potensiTerbaru.length >= 3) {
          break;
        }
      }

      // ========================================================
      // DATA DASHBOARD
      // ========================================================

      return {
        'totalSiswa': daftarSiswa.length,
        'totalBakat': daftarBakat.length,
        'totalKegiatan': 0,
        'daftarSiswa': daftarSiswa,
        'daftarBakat': daftarBakat,
>>>>>>> bbd06dc (update codingan)
        'potensiTerbaru': potensiTerbaru,
      };
    } catch (e) {
      debugPrint('Gagal mengambil data dashboard: $e');
      rethrow;
    }
  }

  // ============================================================
  // 4. REFRESH DASHBOARD
  // ============================================================

  Future<void> _refreshDashboard() async {
    final namaFuture = _ambilNamaGuru();
    final dashboardFuture = _ambilDataDashboard();

    if (!mounted) return;

    setState(() {
      _namaGuruFuture = namaFuture;
      _dashboardFuture = dashboardFuture;
    });

    try {
      await Future.wait([
        namaFuture,
        dashboardFuture,
      ]);
    } catch (e) {
      debugPrint('Gagal refresh dashboard: $e');
    }
  }

  // ============================================================
  // 5. NAVIGASI
  // ============================================================

  void _onNavTap(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushNamed(context, '/data_siswa');
        break;
      case 2:
        Navigator.pushNamed(context, '/riwayat');
        break;
      case 3:
        Navigator.pushNamed(context, '/penilaian_bakat');
        break;
      case 4:
        Navigator.pushNamed(context, '/profil_guru');
        break;
    }
  }

  // ============================================================
  // 6. HEADER
  // ============================================================

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Text(
            'Dashboard Guru',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
        ),
        IconButton(
          onPressed: _refreshDashboard,
          icon: const Icon(
            Icons.refresh,
            color: purple,
            size: 23,
          ),
          tooltip: 'Refresh Dashboard',
        ),
      ],
    );
  }

  // ============================================================
  // 7. WELCOME
  // ============================================================

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Selamat Datang,',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),

        FutureBuilder<String>(
          future: _namaGuruFuture,
          builder: (context, snapshot) {
            return Text(
              '${snapshot.data ?? 'Guru'}!',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            );
          },
        ),

        const SizedBox(height: 10),

        const Text(
          'Berikut ringkasan siswa dan perkembangan bakat yang ditugaskan kepada Anda.',
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 8. DIALOG TOTAL SISWA
  // ============================================================

  void _showDialogSiswa(
    List<Map<String, dynamic>> daftarSiswa,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  color: purple,
                  size: 35,
                ),

                const SizedBox(height: 10),

                const Text(
                  'Total Siswa',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${daftarSiswa.length} siswa ditugaskan kepada Anda',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 16),

                Flexible(
                  child: SizedBox(
                    height: 350,
                    child: daftarSiswa.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada siswa.',
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: daftarSiswa.length,
                            itemBuilder: (context, index) {
                              final siswa = daftarSiswa[index];

                              final nama =
                                  siswa['nama_siswa']?.toString() ?? '-';

                              final kelas =
                                  siswa['kelas']?.toString() ?? '-';

                              final foto =
                                  siswa['foto_profil']?.toString();

                              return Container(
                                margin: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F5FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor:
                                          const Color(0xFFEDEBFF),
                                      backgroundImage:
                                          foto != null &&
                                                  foto.trim().isNotEmpty
                                              ? NetworkImage(foto)
                                              : null,
                                      child: foto == null ||
                                              foto.trim().isEmpty
                                          ? const Icon(
                                              Icons.person,
                                              color: purple,
                                            )
                                          : null,
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            nama,
                                            style: const TextStyle(
                                              fontWeight:
                                                  FontWeight.w600,
                                              color: darkPurple,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            kelas,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 9. DIALOG BAKAT AKTIF
  // ============================================================

  void _showDialogBakat(
    List<Map<String, dynamic>> daftarBakat,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_outline,
                  color: Color(0xFFFFC857),
                  size: 35,
                ),

                const SizedBox(height: 10),

                const Text(
                  'Bakat Aktif',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${daftarBakat.length} bakat yang ditugaskan kepada Anda',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 16),

                Flexible(
                  child: SizedBox(
                    height: 350,
                    child: daftarBakat.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada bakat yang ditugaskan.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: daftarBakat.length,
                            itemBuilder: (context, index) {
                              final bakat = daftarBakat[index];

                              final namaBakat =
                                  bakat['nama_bakat']?.toString() ?? '-';

                              return Container(
                                margin: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                padding: const EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF5DF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      backgroundColor:
                                          Color(0xFFFFE4A8),
                                      child: Icon(
                                        Icons.star,
                                        color: Color(0xFFB77900),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Text(
                                        namaBakat,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: darkPurple,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 10. DIALOG KEGIATAN
  // ============================================================

  void _showDialogKegiatan(int totalKegiatan) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: lightPurple,
                  size: 38,
                ),

                const SizedBox(height: 12),

                const Text(
                  'Kegiatan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Total kegiatan: $totalKegiatan',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Data kegiatan belum dihubungkan dengan tabel kegiatan di Supabase.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 11. KARTU STATISTIK KLIK
  // ============================================================

  Widget _statCard(
    IconData icon,
    String number,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 105,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 12,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 22,
              ),

              const SizedBox(height: 8),

              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 12. STATISTIK
  // ============================================================

  Widget _buildStatistics(
    int totalSiswa,
    int totalBakat,
    int totalKegiatan,
    List<Map<String, dynamic>> daftarSiswa,
    List<Map<String, dynamic>> daftarBakat,
  ) {
    return Row(
      children: [
        // Total siswa bisa diklik
        Expanded(
          child: _statCard(
            Icons.people_alt_outlined,
            totalSiswa.toString(),
            'Total Siswa',
            purple,
            () => _showDialogSiswa(daftarSiswa),
          ),
        ),

        const SizedBox(width: 10),

        // Bakat aktif bisa diklik
        Expanded(
          child: _statCard(
            Icons.star_outline,
            totalBakat.toString(),
            'Bakat Aktif',
            yellow,
            () => _showDialogBakat(daftarBakat),
          ),
        ),

        const SizedBox(width: 10),

        // Kegiatan bisa diklik
        Expanded(
          child: _statCard(
            Icons.calendar_month_outlined,
            totalKegiatan.toString(),
            'Kegiatan',
            lightPurple,
            () => _showDialogKegiatan(totalKegiatan),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 13. JUDUL POTENSI
  // ============================================================

  Widget _buildSectionTitle() {
    return const Text(
      'Potensi Terbaru',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: darkPurple,
      ),
    );
  }

  // ============================================================
  // 14. EMPTY STATE
  // ============================================================

  Widget _buildEmptyPotensi() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: 34,
            color: purple,
          ),

          SizedBox(height: 10),

          Text(
            'Belum ada pengajuan bakat yang ditugaskan kepada Anda',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 15. FOTO DEFAULT
  // ============================================================

  Widget _buildAvatarFallback(
    String initial,
    Color avatarColor,
  ) {
    return Container(
      color: const Color(0xFFEDEBFF),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: darkPurple,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // 16. FOTO SISWA
  // ============================================================

  Widget _buildStudentPhoto(
    String initial,
    String? fotoProfil,
    Color avatarColor, {
    required double size,
  }) {
    final String? url = fotoProfil?.trim();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                key: ValueKey(url),
                width: size,
                height: size,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                gaplessPlayback: true,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return Container(
                    color: const Color(0xFFF5F3FF),
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: purple,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Gagal memuat foto: $error');

                  return _buildAvatarFallback(
                    initial,
                    avatarColor,
                  );
                },
              )
            : _buildAvatarFallback(
                initial,
                avatarColor,
              ),
      ),
    );
  }

  // ============================================================
  // 17. KARTU SISWA
  // ============================================================

  Widget _studentCard(
    String initial,
    String name,
    String kelas,
    String talent,
    Color avatarColor,
    String? fotoProfil, {
    required double fotoSize,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildStudentPhoto(
            initial,
            fotoProfil,
            avatarColor,
            size: fotoSize,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  kelas,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                talent,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFFB77900),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 18. DAFTAR POTENSI TERBARU
  // ============================================================

  Widget _buildPotensiList(
    List<Map<String, dynamic>> potensi, {
    required double fotoSize,
  }) {
    if (potensi.isEmpty) {
      return _buildEmptyPotensi();
    }

    final warnaAvatar = [
      const Color(0xFFFFD9E6),
      const Color(0xFFE3DDFF),
      const Color(0xFFFFE9C2),
    ];

    return Column(
      children: potensi.asMap().entries.map((entry) {
        final index = entry.key;
        final siswa = entry.value;

        final nama = (siswa['nama_siswa'] ?? '-').toString();
        final kelas = (siswa['kelas'] ?? '-').toString();
        final bakat = (siswa['nama_bakat'] ?? '-').toString();
        final fotoProfil = siswa['foto_profil']?.toString();

        final initial = nama.trim().isNotEmpty
            ? nama.trim()[0].toUpperCase()
            : '?';

        return _studentCard(
          initial,
          nama,
          kelas,
          bakat,
          warnaAvatar[index % warnaAvatar.length],
          fotoProfil,
          fotoSize: fotoSize,
        );
      }).toList(),
    );
  }

  // ============================================================
  // 19. ERROR STATE
  // ============================================================

  Widget _buildErrorState(Object error) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 45,
              color: Colors.grey,
            ),

            const SizedBox(height: 12),

            const Text(
              'Gagal memuat data dashboard',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 14),

            ElevatedButton(
              onPressed: _refreshDashboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 20. KONTEN DASHBOARD
  // ============================================================

  Widget _buildDashboardContent(
    Map<String, dynamic> data,
  ) {
    final totalSiswa = data['totalSiswa'] ?? 0;
    final totalBakat = data['totalBakat'] ?? 0;
    final totalKegiatan = data['totalKegiatan'] ?? 0;

    final List<Map<String, dynamic>> potensi =
        List<Map<String, dynamic>>.from(
      data['potensiTerbaru'] ?? [],
    );

    final List<Map<String, dynamic>> daftarSiswa =
        List<Map<String, dynamic>>.from(
      data['daftarSiswa'] ?? [],
    );

    final List<Map<String, dynamic>> daftarBakat =
        List<Map<String, dynamic>>.from(
      data['daftarBakat'] ?? [],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final double fotoSize =
            constraints.maxWidth > 700 ? 76 : 68;

        return RefreshIndicator(
          color: purple,
          onRefresh: _refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              18,
              20,
              18,
              24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 900,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 18),

                    _buildWelcome(),

                    const SizedBox(height: 24),

                    _buildStatistics(
                      totalSiswa,
                      totalBakat,
                      totalKegiatan,
                      daftarSiswa,
                      daftarBakat,
                    ),

                    const SizedBox(height: 28),

                    _buildSectionTitle(),

                    const SizedBox(height: 14),

                    _buildPotensiList(
                      potensi,
                      fotoSize: fotoSize,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 21. BOTTOM NAVIGATION
  // ============================================================

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 7,
            horizontal: 4,
          ),
          child: Row(
            children: [
              _navItem(Icons.home_filled, 'Beranda', 0),
              _navItem(Icons.people_alt_outlined, 'Data Siswa', 1),
              _navItem(Icons.history, 'Riwayat', 2),
              _navItem(Icons.assignment_outlined, 'Penilaian', 3),
              _navItem(Icons.person_outline, 'Profil', 4),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 22. ITEM NAVIGASI
  // ============================================================

  Widget _navItem(
    IconData icon,
    String label,
    int index,
  ) {
    final bool active = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onNavTap(index),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 3,
            horizontal: 1,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 21,
                color: active ? purple : Colors.grey.shade400,
              ),

              const SizedBox(height: 4),

              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  color: active ? purple : Colors.grey.shade400,
                  fontWeight: active
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 23. BUILD UTAMA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _dashboardFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: purple,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildErrorState(snapshot.error!);
                  }

                  return _buildDashboardContent(
                    snapshot.data ?? {},
                  );
                },
              ),
            ),

            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }
}