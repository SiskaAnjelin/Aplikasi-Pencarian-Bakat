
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
  // 1. AMBIL DATA GURU YANG LOGIN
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
        .select('id_guru, nama_guru')
        .eq('user_id', user.id)
        .maybeSingle();

    if (guru == null) {
      throw Exception('Data guru tidak ditemukan.');
    }

    return Map<String, dynamic>.from(guru);
  }

  // ============================================================
  // 2. AMBIL DATA SISWA SESUAI GURU LOGIN
  // ============================================================

  Future<List<Map<String, dynamic>>> _ambilDataSiswa() async {
    final supabase = Supabase.instance.client;

    try {
<<<<<<< HEAD
      // 1. Ambil bidang keahlian guru yang login
      final dataGuru = await supabase
          .from('guru')
          .select('deskripsi')
          .eq('user_id', user.id)
          .maybeSingle();

      final String deskripsiGuru =
          (dataGuru?['deskripsi'] ?? '').toString().toLowerCase().trim();
      final List<String> listKeahlian = deskripsiGuru.isEmpty
          ? []
          : deskripsiGuru
              .split(',')
              .map((e) => e.trim().toLowerCase())
              .where((e) => e.isNotEmpty)
              .toList();

      // Fungsi filter kecocokan bakat dengan bidang keahlian guru
      bool isCocok(String namaBakat, String kategori) {
        if (listKeahlian.isEmpty) return true; // jika belum pilih, tampilkan semua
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

      // Ambil pengajuan bakat dengan kategori
      final pengajuan = await supabase
          .from('pengajuan_bakat')
          .select('id_siswa, bakat:id_bakat(nama_bakat, kategori)')
=======
      // A. Ambil identitas guru
      final guru = await _ambilIdentitasGuru();

      final idGuru = guru['id_guru'];

      debugPrint('Guru login: ${guru['nama_guru']}');
      debugPrint('ID Guru: $idGuru');

      // B. Ambil pengajuan HANYA milik guru login
      final pengajuan = await supabase
          .from('pengajuan_bakat')
          .select('id_siswa, id_bakat, id_guru')
          .eq('id_guru', idGuru)
>>>>>>> bbd06dc (update codingan)
          .order('id_siswa');

      if (pengajuan.isEmpty) {
        debugPrint('Belum ada pengajuan untuk guru ini.');
        return [];
      }

      // C. Kelompokkan ID siswa dan bakat
      final Set<String> idSiswaSet = {};
      final Set<String> idBakatSet = {};

      final Map<String, List<String>> bakatPerSiswa = {};

      for (final item in pengajuan) {
        final idSiswa = item['id_siswa']?.toString();
<<<<<<< HEAD
        final dynamic rawBakat = item['bakat'];
=======
        final idBakat = item['id_bakat']?.toString();
>>>>>>> bbd06dc (update codingan)

        if (idSiswa == null || idBakat == null) {
          continue;
        }

<<<<<<< HEAD
        Map<String, dynamic>? bakat;
        if (rawBakat is Map) {
          bakat = Map<String, dynamic>.from(rawBakat);
        } else if (rawBakat is List && rawBakat.isNotEmpty && rawBakat.first is Map) {
          bakat = Map<String, dynamic>.from(rawBakat.first);
        }

        if (bakat != null) {
          final namaBakat =
              (bakat['nama_bakat'] ?? '').toString().trim();
          final kategoriBakat =
              (bakat['kategori'] ?? '').toString().trim();

          // Filter: Hanya siswa yang memiliki bakat sesuai bidang keahlian guru
          if (!isCocok(namaBakat, kategoriBakat)) continue;

          targetIdSiswaSet.add(idSiswa);
          bakatPerSiswa.putIfAbsent(idSiswa, () => []);

          if (namaBakat.isNotEmpty &&
              !bakatPerSiswa[idSiswa]!.contains(namaBakat)) {
            bakatPerSiswa[idSiswa]!.add(namaBakat);
          }
        }
      }

      // Fallback aman: Jika hasil filter keahlian kosong (misal belum ada siswa yang cocok),
      // tampilkan semua siswa yang ada di pengajuan agar data tidak hilang / kosong.
      if (targetIdSiswaSet.isEmpty) {
        for (final item in pengajuan) {
          final idSiswa = item['id_siswa']?.toString();
          final dynamic rawBakat = item['bakat'];

          if (idSiswa == null || idSiswa.isEmpty) continue;

          Map<String, dynamic>? bakat;
          if (rawBakat is Map) {
            bakat = Map<String, dynamic>.from(rawBakat);
          } else if (rawBakat is List && rawBakat.isNotEmpty && rawBakat.first is Map) {
            bakat = Map<String, dynamic>.from(rawBakat.first);
          }

          targetIdSiswaSet.add(idSiswa);
          bakatPerSiswa.putIfAbsent(idSiswa, () => []);

          if (bakat != null) {
            final namaBakat = (bakat['nama_bakat'] ?? '').toString().trim();
            if (namaBakat.isNotEmpty &&
                !bakatPerSiswa[idSiswa]!.contains(namaBakat)) {
              bakatPerSiswa[idSiswa]!.add(namaBakat);
            }
          }
        }
      }

      if (targetIdSiswaSet.isEmpty) {
=======
        idSiswaSet.add(idSiswa);
        idBakatSet.add(idBakat);

        bakatPerSiswa.putIfAbsent(idSiswa, () => []);
      }

      if (idSiswaSet.isEmpty) {
>>>>>>> bbd06dc (update codingan)
        return [];
      }

      // D. Ambil data siswa berdasarkan ID hasil penugasan
      final siswaList = await supabase
          .from('siswa')
          .select(
            'id_siswa, nama_siswa, kelas, foto_profil',
          )
          .inFilter(
            'id_siswa',
            idSiswaSet.toList(),
          );

      // E. Ambil nama bakat berdasarkan pengajuan guru
      List<dynamic> bakatList = [];

      if (idBakatSet.isNotEmpty) {
        bakatList = await supabase
            .from('bakat')
            .select('id_bakat, nama_bakat')
            .inFilter(
              'id_bakat',
              idBakatSet.toList(),
            );
      }

      // F. Mapping nama bakat
      final Map<String, String> bakatMap = {};

      for (final bakat in bakatList) {
        final idBakat = bakat['id_bakat'].toString();

        bakatMap[idBakat] =
            (bakat['nama_bakat'] ?? '-').toString();
      }

      // G. Hubungkan bakat dengan masing-masing siswa
      for (final item in pengajuan) {
        final idSiswa = item['id_siswa']?.toString();
        final idBakat = item['id_bakat']?.toString();

        if (idSiswa == null || idBakat == null) {
          continue;
        }

        final namaBakat = bakatMap[idBakat];

        if (namaBakat == null || namaBakat.isEmpty) {
          continue;
        }

        bakatPerSiswa.putIfAbsent(idSiswa, () => []);

        if (!bakatPerSiswa[idSiswa]!.contains(namaBakat)) {
          bakatPerSiswa[idSiswa]!.add(namaBakat);
        }
      }

      // H. Susun hasil akhir siswa
      final List<Map<String, dynamic>> hasil = [];

      for (final siswa in siswaList) {
        final idSiswa = siswa['id_siswa'].toString();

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

      debugPrint('================================');
      debugPrint('GURU: ${guru['nama_guru']}');
      debugPrint('TOTAL PENGAJUAN: ${pengajuan.length}');
      debugPrint('TOTAL SISWA: ${hasil.length}');
      debugPrint('TOTAL BAKAT: ${idBakatSet.length}');
      debugPrint('================================');

      return hasil;
    } catch (e) {
      debugPrint('ERROR AMBIL DATA SISWA: $e');
      rethrow;
    }
  }

  // ============================================================
  // 3. REFRESH DATA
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
  // 4. SEARCH DAN SORTING
  // ============================================================

  List<Map<String, dynamic>> _filteredSiswa(
    List<Map<String, dynamic>> data,
  ) {
    final hasil = data.where((siswa) {
      final nama = siswa['nama']
          .toString()
          .toLowerCase();

      final kelas = siswa['kelas']
          .toString()
          .toLowerCase();

      final bakat = siswa['bakat']
          .toString()
          .toLowerCase();

      return nama.contains(_searchQuery) ||
          kelas.contains(_searchQuery) ||
          bakat.contains(_searchQuery);
    }).toList();

    hasil.sort((a, b) {
      final namaA = a['nama'].toString().toLowerCase();
      final namaB = b['nama'].toString().toLowerCase();

      return _sortType == 'A-Z'
          ? namaA.compareTo(namaB)
          : namaB.compareTo(namaA);
    });

    return hasil;
  }

  // ============================================================
  // 5. NAVIGASI DETAIL SISWA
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
  // 6. FOTO PROFIL SISWA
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
  // 7. FOTO DEFAULT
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
  // 8. SEARCH DAN SORT BAR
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
  // 9. CARD DATA SISWA
  // ============================================================

  Widget _buildSiswaCard(
    Map<String, dynamic> siswa, {
    required double fotoSize,
  }) {
    final daftarBakat = siswa['bakat'].toString();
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
                      'Kelas: ${siswa['kelas']}',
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
  // 10. EMPTY STATE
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
  // 11. ERROR STATE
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
  // 12. PAGINATION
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
        ],
      ),
    );
  }

  // ============================================================
  // 13. BUILD HALAMAN UTAMA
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
