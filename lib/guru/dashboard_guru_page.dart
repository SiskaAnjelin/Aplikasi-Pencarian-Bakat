
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardGuruPage extends StatefulWidget {
  const DashboardGuruPage({super.key});

  @override
  State<DashboardGuruPage> createState() => _DashboardGuruPageState();
}

class _DashboardGuruPageState extends State<DashboardGuruPage> {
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

  // ---------------------------------------------------------------
  // 1. AMBIL NAMA GURU
  // ---------------------------------------------------------------

  Future<String> _ambilNamaGuru() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) return 'Guru';

    try {
      final data = await supabase
          .from('guru')
          .select('nama_guru')
          .eq('user_id', user.id)
          .maybeSingle();

      return data?['nama_guru']?.toString() ?? 'Guru';
    } catch (e) {
      debugPrint('Gagal mengambil nama guru: $e');
      return 'Guru';
    }
  }

  // ---------------------------------------------------------------
  // 2. AMBIL DATA DASHBOARD
  // ---------------------------------------------------------------

  Future<Map<String, dynamic>> _ambilDataDashboard() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    try {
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

      final dataPengajuan = await supabase
          .from('pengajuan_bakat')
          .select('id_siswa, id_bakat, tanggal_pengajuan')
          .order('tanggal_pengajuan', ascending: false);

      final Map<String, Map<String, dynamic>> siswaMap = {};

      for (final siswa in dataSiswa) {
        siswaMap[siswa['id_siswa'].toString()] =
            Map<String, dynamic>.from(siswa);
      }

      final Map<String, Map<String, dynamic>> bakatMap = {};

      for (final bakat in dataBakat) {
        bakatMap[bakat['id_bakat'].toString()] =
            Map<String, dynamic>.from(bakat);
      }

      final List<Map<String, dynamic>> potensiTerbaru = [];
      final Set<String> idSiswaSesuaiKeahlian = {};

      for (final pengajuan in dataPengajuan) {
        final idSiswa = pengajuan['id_siswa']?.toString();
        final idBakat = pengajuan['id_bakat']?.toString();

        final siswa = siswaMap[idSiswa];
        final bakat = bakatMap[idBakat];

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
        'potensiTerbaru': potensiTerbaru,
      };
    } catch (e) {
      debugPrint('Gagal mengambil data dashboard: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------
  // 3. REFRESH
  // ---------------------------------------------------------------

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
      debugPrint('Gagal refresh: $e');
    }
  }

  // ---------------------------------------------------------------
  // 4. NAVIGASI
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 5. HEADER
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 6. SAPAAN GURU
  // ---------------------------------------------------------------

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
          'Berikut ringkasan data siswa dan perkembangan bakat.',
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  // 7. KARTU STATISTIK
  // ---------------------------------------------------------------

  Widget _statCard(
    IconData icon,
    String number,
    String label,
    Color color,
  ) {
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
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
    );
  }

  // ---------------------------------------------------------------
  // 8. STATISTIK
  // ---------------------------------------------------------------

  Widget _buildStatistics(
    int totalSiswa,
    int totalBakat,
    int totalKegiatan,
  ) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            Icons.people_alt_outlined,
            totalSiswa.toString(),
            'Total Siswa',
            purple,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            Icons.star_outline,
            totalBakat.toString(),
            'Bakat Aktif',
            yellow,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            Icons.calendar_month_outlined,
            totalKegiatan.toString(),
            'Kegiatan',
            lightPurple,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  // 9. JUDUL POTENSI
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 10. EMPTY STATE
  // ---------------------------------------------------------------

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
            'Belum ada pengajuan bakat',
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

  // ---------------------------------------------------------------
  // 11. FOTO DEFAULT
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 12. FOTO PROFIL SISWA
  // Ukuran 68 HP dan 76 layar lebar.
  // ---------------------------------------------------------------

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
                  debugPrint('Gagal memuat foto: $url');
                  debugPrint('Error foto: $error');

                  return _buildAvatarFallback(
                    initial,
                    avatarColor,
                  );
                },
              )
            : _buildAvatarFallback(initial, avatarColor),
      ),
    );
  }

  // ---------------------------------------------------------------
  // 13. KARTU POTENSI SISWA
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 14. DAFTAR POTENSI TERBARU
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 15. ERROR STATE
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 16. KONTEN DASHBOARD
  // ---------------------------------------------------------------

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

    return LayoutBuilder(
      builder: (context, constraints) {
        final double fotoSize =
            constraints.maxWidth > 700 ? 76 : 68;

        return RefreshIndicator(
          color: purple,
          onRefresh: _refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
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

  // ---------------------------------------------------------------
  // 17. BOTTOM NAVIGATION
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 18. ITEM NAVIGASI
  // ---------------------------------------------------------------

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

  // ---------------------------------------------------------------
  // 19. BUILD UTAMA
  // ---------------------------------------------------------------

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
