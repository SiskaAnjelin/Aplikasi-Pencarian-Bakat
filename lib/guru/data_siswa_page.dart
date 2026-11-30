
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'detail_bakat_page.dart';

class DataSiswaPage extends StatefulWidget {
  const DataSiswaPage({super.key});

  @override
  State<DataSiswaPage> createState() => _DataSiswaPageState();
}

class _DataSiswaPageState extends State<DataSiswaPage> {
  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';
  String _sortType = 'A-Z';

  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  late Future<List<Map<String, dynamic>>> _siswaFuture;

  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF202044);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color background = Color(0xFFF8F9FE);

  @override
  void initState() {
    super.initState();
    _siswaFuture = _ambilDataSiswa();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // 1. AMBIL IDENTITAS GURU YANG LOGIN
  // ============================================================

  Future<Map<String, dynamic>> _ambilIdentitasGuru() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception(
        'Guru belum login. Silakan login kembali.',
      );
    }

    final guru = await supabase
        .from('guru')
        .select('id_guru, nama_guru, deskripsi')
        .eq('user_id', user.id)
        .maybeSingle();

    if (guru == null) {
      throw Exception('Data guru tidak ditemukan.');
    }

    return Map<String, dynamic>.from(guru);
  }

  // ============================================================
  // 2. FILTER KECOCOKAN BIDANG KEAHLIAN GURU
  // ============================================================

  bool _isBakatCocok(
    String namaBakat,
    String kategori,
    List<String> listKeahlian,
  ) {
    if (listKeahlian.isEmpty) {
      return true;
    }

    final namaLower = namaBakat.toLowerCase().trim();
    final kategoriLower = kategori.toLowerCase().trim();

    for (final keahlian in listKeahlian) {
      final k = keahlian.toLowerCase().trim();

      if (k.isEmpty) continue;

      // Kecocokan langsung.
      if (kategoriLower.contains(k) ||
          k.contains(kategoriLower) ||
          namaLower.contains(k) ||
          k.contains(namaLower)) {
        return true;
      }

      // Bidang seni.
      if (k.contains('seni')) {
        if (kategoriLower.contains('seni') ||
            kategoriLower.contains('musik') ||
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

      // Bidang sains.
      if (k.contains('sains') || k.contains('ipa')) {
        if (kategoriLower.contains('sains') ||
            kategoriLower.contains('ipa') ||
            namaLower.contains('kimia') ||
            namaLower.contains('biologi') ||
            namaLower.contains('fisika') ||
            namaLower.contains('karya ilmiah')) {
          return true;
        }
      }

      // Bidang teknologi.
      if (k.contains('teknologi') ||
          k.contains('komputer') ||
          k == 'it') {
        if (kategoriLower.contains('teknologi') ||
            namaLower.contains('web') ||
            namaLower.contains('coding') ||
            namaLower.contains('rpl') ||
            namaLower.contains('komputer')) {
          return true;
        }
      }

      // Bidang matematika.
      if (k.contains('matematika')) {
        if (kategoriLower.contains('matematika') ||
            namaLower.contains('matematika')) {
          return true;
        }
      }

      // Bidang bahasa.
      if (k.contains('bahasa')) {
        if (kategoriLower.contains('bahasa') ||
            namaLower.contains('mandarin') ||
            namaLower.contains('inggris')) {
          return true;
        }
      }
    }

    return false;
  }

  // ============================================================
  // 3. AMBIL DATA SISWA SESUAI GURU LOGIN
  // ============================================================

  Future<List<Map<String, dynamic>>> _ambilDataSiswa() async {
    final supabase = Supabase.instance.client;

    try {
      // --------------------------------------------------------
      // A. AMBIL IDENTITAS GURU
      // --------------------------------------------------------

      final guru = await _ambilIdentitasGuru();

      final idGuru = guru['id_guru'].toString();

      final deskripsiGuru =
          (guru['deskripsi'] ?? '').toString().toLowerCase().trim();

      debugPrint('================================');
      debugPrint('GURU LOGIN: ${guru['nama_guru']}');
      debugPrint('ID GURU: $idGuru');
      debugPrint('KEAHLIAN: $deskripsiGuru');

      // --------------------------------------------------------
      // B. PISAHKAN BIDANG KEAHLIAN
      // --------------------------------------------------------

      final List<String> listKeahlian = deskripsiGuru.isEmpty
          ? []
          : deskripsiGuru
              .split(',')
              .map((e) => e.trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toList();

      // --------------------------------------------------------
      // C. AMBIL PENGAJUAN MILIK GURU LOGIN
      // --------------------------------------------------------

      final List<dynamic> pengajuan = await supabase
          .from('pengajuan_bakat')
          .select('id_siswa, id_bakat, id_guru')
          .eq('id_guru', idGuru)
          .order('id_siswa');

      if (pengajuan.isEmpty) {
        debugPrint('Belum ada pengajuan untuk guru ini.');
        debugPrint('================================');
        return [];
      }

      // --------------------------------------------------------
      // D. KUMPULKAN ID SISWA DAN ID BAKAT
      // --------------------------------------------------------

      final Set<String> idSiswaSet = {};
      final Set<String> idBakatSet = {};

      final Map<String, List<String>> bakatPerSiswa = {};

      for (final item in pengajuan) {
        final idSiswa = item['id_siswa']?.toString();
        final idBakat = item['id_bakat']?.toString();

        if (idSiswa == null ||
            idSiswa.isEmpty ||
            idBakat == null ||
            idBakat.isEmpty) {
          continue;
        }

        idSiswaSet.add(idSiswa);
        idBakatSet.add(idBakat);

        bakatPerSiswa.putIfAbsent(idSiswa, () => []);
      }

      if (idSiswaSet.isEmpty) {
        debugPrint('Tidak ada ID siswa yang valid.');
        return [];
      }

      // --------------------------------------------------------
      // E. AMBIL DATA BAKAT
      // --------------------------------------------------------

      List<dynamic> bakatList = [];

      if (idBakatSet.isNotEmpty) {
        bakatList = await supabase
            .from('bakat')
            .select('id_bakat, nama_bakat, kategori')
            .inFilter(
              'id_bakat',
              idBakatSet.toList(),
            );
      }

      // --------------------------------------------------------
      // F. MAPPING DATA BAKAT
      // --------------------------------------------------------

      final Map<String, Map<String, dynamic>> bakatMap = {};

      for (final item in bakatList) {
        final bakat = Map<String, dynamic>.from(item);

        final id = bakat['id_bakat']?.toString();

        if (id != null && id.isNotEmpty) {
          bakatMap[id] = bakat;
        }
      }

      // --------------------------------------------------------
      // G. HUBUNGKAN BAKAT DENGAN SISWA
      // --------------------------------------------------------

      final Map<String, List<String>> bakatSemuaSiswa = {};

      for (final item in pengajuan) {
        final idSiswa = item['id_siswa']?.toString();
        final idBakat = item['id_bakat']?.toString();

        if (idSiswa == null ||
            idSiswa.isEmpty ||
            idBakat == null ||
            idBakat.isEmpty) {
          continue;
        }

        final bakat = bakatMap[idBakat];

        if (bakat == null) continue;

        final namaBakat =
            (bakat['nama_bakat'] ?? '').toString().trim();

        final kategori =
            (bakat['kategori'] ?? '').toString().trim();

        if (namaBakat.isEmpty) continue;

        bakatSemuaSiswa.putIfAbsent(idSiswa, () => []);

        if (!bakatSemuaSiswa[idSiswa]!.contains(namaBakat)) {
          bakatSemuaSiswa[idSiswa]!.add(namaBakat);
        }

        // Filter berdasarkan keahlian guru.
        if (_isBakatCocok(
          namaBakat,
          kategori,
          listKeahlian,
        )) {
          bakatPerSiswa.putIfAbsent(idSiswa, () => []);

          if (!bakatPerSiswa[idSiswa]!.contains(namaBakat)) {
            bakatPerSiswa[idSiswa]!.add(namaBakat);
          }
        }
      }

      // --------------------------------------------------------
      // H. TENTUKAN SISWA YANG AKAN DITAMPILKAN
      // --------------------------------------------------------

      Set<String> targetIdSiswaSet = {};

      for (final entry in bakatPerSiswa.entries) {
        if (entry.value.isNotEmpty) {
          targetIdSiswaSet.add(entry.key);
        }
      }

      // Jika tidak ada kecocokan keahlian,
      // tampilkan seluruh siswa yang ditugaskan.
      if (targetIdSiswaSet.isEmpty) {
        targetIdSiswaSet = Set<String>.from(idSiswaSet);

        bakatPerSiswa.clear();

        for (final idSiswa in idSiswaSet) {
          bakatPerSiswa[idSiswa] = List<String>.from(
            bakatSemuaSiswa[idSiswa] ?? [],
          );
        }
      }

      // --------------------------------------------------------
      // I. AMBIL DATA SISWA
      // --------------------------------------------------------

      final List<dynamic> siswaList = await supabase
          .from('siswa')
          .select(
            'id_siswa, nama_siswa, kelas, foto_profil',
          )
          .inFilter(
            'id_siswa',
            targetIdSiswaSet.toList(),
          );

      // --------------------------------------------------------
      // J. SUSUN DATA SISWA
      // --------------------------------------------------------

      final List<Map<String, dynamic>> hasil = [];

      final Set<String> siswaSudahDitampilkan = {};

      for (final item in siswaList) {
        final siswa = Map<String, dynamic>.from(item);

        final idSiswa = siswa['id_siswa']?.toString();

        if (idSiswa == null ||
            idSiswa.isEmpty ||
            siswaSudahDitampilkan.contains(idSiswa)) {
          continue;
        }

        siswaSudahDitampilkan.add(idSiswa);

        final daftarBakat = bakatPerSiswa[idSiswa] ?? [];

        hasil.add({
          'id_siswa': siswa['id_siswa'],
          'nama': siswa['nama_siswa'] ?? 'Tanpa Nama',
          'kelas': siswa['kelas'] ?? '-',
          'nis': '-',
          'foto_profil': siswa['foto_profil'],
          'bakat': daftarBakat.isNotEmpty
              ? daftarBakat.join(', ')
              : 'Belum ada bakat',
        });
      }

      // --------------------------------------------------------
      // K. DEBUG DATA
      // --------------------------------------------------------

      debugPrint('================================');
      debugPrint('GURU: ${guru['nama_guru']}');
      debugPrint('TOTAL PENGAJUAN: ${pengajuan.length}');
      debugPrint('TOTAL ID SISWA: ${idSiswaSet.length}');
      debugPrint('TOTAL SISWA DITAMPILKAN: ${hasil.length}');
      debugPrint('TOTAL BAKAT: ${idBakatSet.length}');
      debugPrint('================================');

      return hasil;
    } catch (e, stackTrace) {
      debugPrint('================================');
      debugPrint('ERROR AMBIL DATA SISWA: $e');
      debugPrint('STACK TRACE: $stackTrace');
      debugPrint('================================');

      rethrow;
    }
  }

  // ============================================================
  // 4. REFRESH DATA
  // ============================================================

  Future<void> _refreshData() async {
    final futureBaru = _ambilDataSiswa();

    if (!mounted) return;

    setState(() {
      _currentPage = 1;
      _siswaFuture = futureBaru;
    });

    try {
      await futureBaru;
    } catch (e) {
      debugPrint('Gagal refresh data siswa: $e');
    }
  }

  // ============================================================
  // 5. SEARCH DAN SORTING
  // ============================================================

  List<Map<String, dynamic>> _filteredSiswa(
    List<Map<String, dynamic>> data,
  ) {
    final hasil = data.where((siswa) {
      final nama = (siswa['nama'] ?? '')
          .toString()
          .toLowerCase();

      final kelas = (siswa['kelas'] ?? '')
          .toString()
          .toLowerCase();

      final bakat = (siswa['bakat'] ?? '')
          .toString()
          .toLowerCase();

      return nama.contains(_searchQuery) ||
          kelas.contains(_searchQuery) ||
          bakat.contains(_searchQuery);
    }).toList();

    hasil.sort((a, b) {
      final namaA =
          (a['nama'] ?? '').toString().toLowerCase();

      final namaB =
          (b['nama'] ?? '').toString().toLowerCase();

      return _sortType == 'A-Z'
          ? namaA.compareTo(namaB)
          : namaB.compareTo(namaA);
    });

    return hasil;
  }

  // ============================================================
  // 6. NAVIGASI DETAIL SISWA
  // ============================================================

  void _bukaDetailSiswa(Map<String, dynamic> siswa) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailBakatGuruPage(
          idSiswa: siswa['id_siswa'].toString(),
        ),
      ),
    );
  }

  // ============================================================
  // 7. FOTO PROFIL SISWA
  // ============================================================

  Widget _fotoSiswa(
    Map<String, dynamic> siswa, {
    double size = 68,
  }) {
    final foto = siswa['foto_profil']?.toString();
    final nama = siswa['nama']?.toString() ?? 'S';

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
        child: foto != null && foto.trim().isNotEmpty
            ? Image.network(
                foto,
                key: ValueKey(foto),
                width: size,
                height: size,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) {
                  return _inisialSiswa(nama);
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return Container(
                    color: lightPurple,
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
              )
            : _inisialSiswa(nama),
      ),
    );
  }

  // ============================================================
  // 8. FOTO DEFAULT
  // ============================================================

  Widget _inisialSiswa(String nama) {
    return Container(
      color: lightPurple,
      alignment: Alignment.center,
      child: Text(
        nama.trim().isNotEmpty
            ? nama.trim()[0].toUpperCase()
            : 'S',
        style: const TextStyle(
          color: purple,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
    );
  }

  // ============================================================
  // 9. SEARCH DAN SORT BAR
  // ============================================================

  Widget _buildSearchSortBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                  _currentPage = 1;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari nama, kelas, atau bakat...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[400],
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.grey[400],
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: PopupMenuButton<String>(
            icon: const Icon(
              Icons.sort_rounded,
              color: purple,
            ),
            tooltip: 'Urutkan Siswa',
            initialValue: _sortType,
            onSelected: (value) {
              setState(() {
                _sortType = value;
                _currentPage = 1;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'A-Z',
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_downward_rounded,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text('Nama A - Z'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'Z-A',
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_upward_rounded,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text('Nama Z - A'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 10. CARD DATA SISWA
  // ============================================================

  Widget _buildSiswaCard(
    Map<String, dynamic> siswa, {
    required double fotoSize,
  }) {
    final daftarBakat =
        (siswa['bakat'] ?? 'Belum ada bakat').toString();

    final bakatPertama = daftarBakat.split(',').first.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _bukaDetailSiswa(siswa),
          child: Row(
            children: [
              _fotoSiswa(
                siswa,
                size: fotoSize,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      siswa['nama'] ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: darkPurple,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kelas: ${siswa['kelas'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: purple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        bakatPertama,
                        style: const TextStyle(
                          color: purple,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 11. EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 48,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Siswa tidak ditemukan'
                  : 'Belum ada siswa yang ditugaskan kepada Anda',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 12. ERROR STATE
  // ============================================================

  Widget _buildErrorState(Object error) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil data siswa',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _refreshData,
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
  // 13. PAGINATION
  // ============================================================

  Widget _buildPagination(int totalItems) {
    final totalPages = (totalItems / _itemsPerPage).ceil();

    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Hal $_currentPage dari $totalPages ($totalItems siswa)',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_left,
              size: 22,
            ),
            onPressed: _currentPage > 1
                ? () {
                    setState(() {
                      _currentPage--;
                    });
                  }
                : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_right,
              size: 22,
            ),
            onPressed: _currentPage < totalPages
                ? () {
                    setState(() {
                      _currentPage++;
                    });
                  }
                : null,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 14. BUILD HALAMAN UTAMA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFF1A1A2E),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Data Siswa',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(
              Icons.refresh,
              color: purple,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool layarLebar =
                constraints.maxWidth > 700;

            final double horizontalPadding =
                layarLebar ? 32 : 16;

            final double fotoSize =
                layarLebar ? 76 : 68;

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    14,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 900,
                      ),
                      child: _buildSearchSortBar(),
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<
                      List<Map<String, dynamic>>>(
                    future: _siswaFuture,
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
                        return _buildErrorState(
                          snapshot.error!,
                        );
                      }

                      final data = snapshot.data ?? [];

                      final filtered = _filteredSiswa(data);

                      if (filtered.isEmpty) {
                        return _buildEmptyState();
                      }

                      final totalItems = filtered.length;

                      final totalPages =
                          (totalItems / _itemsPerPage).ceil();

                      final currentPage =
                          _currentPage.clamp(1, totalPages);

                      if (_currentPage != currentPage) {
                        WidgetsBinding.instance
                            .addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() {
                              _currentPage = currentPage;
                            });
                          }
                        });
                      }

                      final startIndex =
                          (currentPage - 1) * _itemsPerPage;

                      final endIndex =
                          (startIndex + _itemsPerPage)
                              .clamp(0, totalItems);

                      final paginatedList = filtered.sublist(
                        startIndex,
                        endIndex,
                      );

                      return RefreshIndicator(
                        onRefresh: _refreshData,
                        color: purple,
                        child: ListView.builder(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                            vertical: 8,
                          ),
                          itemCount: paginatedList.length,
                          itemBuilder: (context, index) {
                            return Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(
                                  maxWidth: 900,
                                ),
                                child: _buildSiswaCard(
                                  paginatedList[index],
                                  fotoSize: fotoSize,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _siswaFuture,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData ||
                        snapshot.hasError ||
                        snapshot.data!.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final filteredAll =
                        _filteredSiswa(snapshot.data!);

                    if (filteredAll.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 900,
                        ),
                        child: _buildPagination(
                          filteredAll.length,
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}