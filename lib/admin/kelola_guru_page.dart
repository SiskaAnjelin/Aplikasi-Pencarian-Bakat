
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tambah_guru_page.dart';

class KelolaGuruPage extends StatefulWidget {
  final bool standalone;

  const KelolaGuruPage({
    super.key,
    this.standalone = false,
  });

  @override
  State<KelolaGuruPage> createState() => _KelolaGuruPageState();
}

class _KelolaGuruPageState extends State<KelolaGuruPage> {
  final supabase = Supabase.instance.client;

  // SEARCH, SORT, DAN PAGINATION
  String _searchQuery = '';
  String _sortType = 'A-Z';

  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  late Future<List<Map<String, dynamic>>> _futureGuru;

  // WARNA
  static const Color purple = Color(0xFF6C5CE7);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color darkPurple = Color(0xFF2D3142);
  static const Color background = Color(0xFFF8F9FE);

  @override
  void initState() {
    super.initState();
    _loadGuru();
  }

  // ==========================================
  // MENGAMBIL DATA GURU
  // ==========================================

  void _loadGuru() {
    _futureGuru = supabase
        .from('guru')
        .select()
        .order('nama_guru', ascending: true);
  }

  // ==========================================
  // REFRESH DATA
  // ==========================================

  Future<void> _refreshGuru() async {
    setState(() {
      _currentPage = 1;
      _loadGuru();
    });

    try {
      await _futureGuru;
    } catch (e) {
      debugPrint('Gagal refresh guru: $e');
    }
  }

  // ==========================================
  // MENGHAPUS DATA GURU
  // PRIMARY KEY: id_guru (UUID)
  // ==========================================

<<<<<<< HEAD
  Future<void> _hapusGuru(dynamic id, String nama, {dynamic userId}) async {
    if (id == null) return;
=======
  Future<void> _hapusGuru(dynamic id, String nama) async {
    if (id == null || id.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID guru tidak ditemukan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
>>>>>>> bbd06dc (update codingan)

    // Konfirmasi penghapusan
    final konfirmasi = await showDialog<bool>(
      context: context,
<<<<<<< HEAD
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Hapus Guru Juri',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: darkPurple,
          ),
        ),
        content: Text(
          'Yakin ingin menghapus guru juri $nama?',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
=======
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Hapus Guru Juri',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
>>>>>>> bbd06dc (update codingan)
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus guru $nama?',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(ctx, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    try {
<<<<<<< HEAD
      // 1. Bersihkan relasi di tabel penilaian terlebih dahulu
      try {
        await supabase
            .from('penilaian')
            .delete()
            .eq('id_guru', id);
      } catch (_) {}

      if (userId != null && userId.toString().isNotEmpty) {
        try {
          await supabase
              .from('penilaian')
              .delete()
              .eq('id_guru', userId.toString());
        } catch (_) {}
      }

      // 2. Lepaskan relasi di tabel jadwal_kegiatan jika guru ini ditugaskan
      try {
        await supabase
            .from('jadwal_kegiatan')
            .update({'id_guru': null})
            .eq('id_guru', id);
      } catch (_) {
        try {
          await supabase
              .from('jadwal_kegiatan')
              .delete()
              .eq('id_guru', id);
        } catch (_) {}
      }

      if (userId != null && userId.toString().isNotEmpty) {
        try {
          await supabase
              .from('jadwal_kegiatan')
              .update({'id_guru': null})
              .eq('id_guru', userId.toString());
        } catch (_) {
          try {
            await supabase
                .from('jadwal_kegiatan')
                .delete()
                .eq('id_guru', userId.toString());
          } catch (_) {}
        }
      }

      // 3. Hapus data guru dari tabel guru (mendukung kolom id_guru atau id)
      try {
        await supabase
            .from('guru')
            .delete()
            .eq('id_guru', id);
      } catch (_) {
        await supabase
            .from('guru')
            .delete()
            .eq('id', id);
=======
      // HAPUS BERDASARKAN PRIMARY KEY id_guru
      final hasil = await supabase
          .from('guru')
          .delete()
          .eq('id_guru', id.toString())
          .select('id_guru');

      // Memastikan data benar-benar terhapus
      if (hasil.isEmpty) {
        throw Exception(
          'Data tidak terhapus. Periksa ID guru dan izin DELETE RLS Supabase.',
        );
>>>>>>> bbd06dc (update codingan)
      }

      if (!mounted) return;

<<<<<<< HEAD
      // Pop-up kedua: Centang hijau "Penghapusan Berhasil"
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Penghapusan Berhasil',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: darkPurple,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Data guru $nama berhasil dihapus.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
=======
      // Pesan berhasil
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Guru $nama berhasil dihapus.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
>>>>>>> bbd06dc (update codingan)
        ),
      );

      // Refresh daftar guru
      await _refreshGuru();

    } on PostgrestException catch (e) {
      if (!mounted) return;

      debugPrint('GAGAL HAPUS GURU');
      debugPrint('Message: ${e.message}');
      debugPrint('Code: ${e.code}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus guru: ${e.message}',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 7),
          behavior: SnackBarBehavior.floating,
        ),
      );

    } catch (e) {
      if (!mounted) return;

      debugPrint('Error hapus guru: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus guru: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ==========================================
  // FOTO PROFIL
  // ==========================================

  Widget _buildFotoProfil(String? fotoUrl, String nama) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 2,
        ),
      ),
      child: ClipOval(
        child: fotoUrl != null && fotoUrl.trim().isNotEmpty
            ? Image.network(
                fotoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return _fotoDefault(nama);
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: CircularProgressIndicator(
                      color: purple,
                      strokeWidth: 2,
                    ),
                  );
                },
              )
            : _fotoDefault(nama),
      ),
    );
  }

  // ==========================================
  // FOTO DEFAULT
  // ==========================================

  Widget _fotoDefault(String nama) {
    final inisial = nama.isNotEmpty
        ? nama[0].toUpperCase()
        : 'G';

    return Container(
      color: lightPurple,
      alignment: Alignment.center,
      child: Text(
        inisial,
        style: const TextStyle(
          color: purple,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
    );
  }

  // ==========================================
  // SEARCH DAN SORTING
  // ==========================================

  List<Map<String, dynamic>> _prosesData(
    List<Map<String, dynamic>> data,
  ) {
    final filtered = data.where((item) {
      final nama = (item['nama_guru'] ?? '')
          .toString()
          .toLowerCase();

      return nama.contains(_searchQuery.toLowerCase());
    }).toList();

    filtered.sort((a, b) {
      final namaA = (a['nama_guru'] ?? '')
          .toString()
          .toLowerCase();

      final namaB = (b['nama_guru'] ?? '')
          .toString()
          .toLowerCase();

      if (_sortType == 'A-Z') {
        return namaA.compareTo(namaB);
      }

      return namaB.compareTo(namaA);
    });

    return filtered;
  }

  // ==========================================
  // SEARCH DAN SORT BAR
  // ==========================================

  Widget _searchDanSort() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
                _currentPage = 1;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari nama guru...',
              hintStyle: const TextStyle(fontSize: 13),
              prefixIcon: const Icon(
                Icons.search,
                size: 21,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: purple,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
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
            tooltip: 'Urutkan Guru',
            onSelected: (value) {
              setState(() {
                _sortType = value;
                _currentPage = 1;
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'A-Z',
                child: Row(
                  children: [
                    Icon(Icons.arrow_downward, size: 18),
                    SizedBox(width: 8),
                    Text('Nama A - Z'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'Z-A',
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward, size: 18),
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

  // ==========================================
  // TOMBOL TAMBAH GURU
  // ==========================================

  Widget _tombolTambah() {
    return ElevatedButton.icon(
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const TambahGuruPage(),
          ),
        );

        if (!mounted) return;

        await _refreshGuru();
      },
      icon: const Icon(
        Icons.add,
        size: 20,
      ),
      label: const Text(
        'Tambah Guru',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        elevation: 2,
      ),
    );
  }

  // ==========================================
  // CARD GURU
  // ==========================================

  Widget _cardGuru(Map<String, dynamic> item) {
    final nama = (item['nama_guru'] ?? 'Guru').toString();

    final nip = (item['nip'] ?? '-').toString();

    final email = (item['email'] ?? '-').toString();

    final bidang = (item['deskripsi'] ?? '-').toString();

    final foto = item['foto_profil']?.toString();

    // ID utama tabel guru adalah id_guru
    final idGuru = item['id_guru'];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildFotoProfil(foto, nama),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'NIP: $nip',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Bidang: $bidang',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          // MENU EDIT DAN HAPUS
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.more_vert,
              color: purple,
            ),
            tooltip: 'Aksi Guru',
            onSelected: (value) async {
              if (value == 'edit') {
                await _editGuru(item);
              } else if (value == 'hapus') {
                await _hapusGuru(idGuru, nama);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color: Colors.blue,
                      size: 19,
                    ),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
<<<<<<< HEAD

              // Tombol aksi menyesuaikan lebar layar
              if (isNarrow)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.more_vert,
                    color: purple,
                  ),
                  onSelected: (value) async {
                    if (value == 'edit') {
                      await _editGuru(item);
                    } else if (value == 'hapus') {
                      await _hapusGuru(
                        item['id_guru'] ?? item['id'],
                        nama,
                        userId: item['user_id'],
                      );
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: 'hapus',
                      child: Text('Hapus'),
=======
              PopupMenuItem(
                value: 'hapus',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 19,
>>>>>>> bbd06dc (update codingan)
                    ),
                    SizedBox(width: 10),
                    Text('Hapus'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
<<<<<<< HEAD
  // TOMBOL EDIT DAN HAPUS
  // ==========================================

  Widget _tombolAksi(
    Map<String, dynamic> item,
    String nama,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
          icon: const Icon(
            Icons.edit_outlined,
            color: Colors.blue,
            size: 19,
          ),
          onPressed: () => _editGuru(item),
        ),

        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.red,
            size: 19,
          ),
          onPressed: () {
            _hapusGuru(
              item['id_guru'] ?? item['id'],
              nama,
              userId: item['user_id'],
            );
          },
        ),
      ],
    );
  }

  // ==========================================
  // NAVIGASI EDIT GURU
=======
  // EDIT GURU
>>>>>>> bbd06dc (update codingan)
  // ==========================================

  Future<void> _editGuru(
    Map<String, dynamic> item,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TambahGuruPage(
          guruData: item,
        ),
      ),
    );

    if (!mounted) return;

    await _refreshGuru();
  }

  // ==========================================
  // PAGINATION
  // ==========================================

  Widget _pagination(int totalItems) {
    final totalPages = (totalItems / _itemsPerPage)
        .ceil()
        .clamp(1, 9999);

    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Halaman $_currentPage dari $totalPages ($totalItems guru)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
              ),
            ),
          ),

          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left),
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
            icon: const Icon(Icons.chevron_right),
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

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        title: const Text(
          'Guru Juri',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding =
                constraints.maxWidth < 400 ? 14.0 : 20.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1000,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      // SEARCH DAN SORT
                      _searchDanSort(),

                      const SizedBox(height: 14),

                      // TOMBOL TAMBAH
                      Align(
                        alignment: Alignment.centerRight,
                        child: _tombolTambah(),
                      ),

                      const SizedBox(height: 16),

                      // LIST DATA GURU
                      Expanded(
                        child: FutureBuilder<
                            List<Map<String, dynamic>>>(
                          future: _futureGuru,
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
                              return Center(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                      size: 45,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Gagal mengambil data guru:\n${snapshot.error}',
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      onPressed: _refreshGuru,
                                      child: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final data = snapshot.data ?? [];

                            final filtered = _prosesData(data);

                            if (filtered.isEmpty) {
                              return RefreshIndicator(
                                onRefresh: _refreshGuru,
                                color: purple,
                                child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(
                                      height: 350,
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.people_outline,
                                              size: 55,
                                              color: Colors.grey.shade400,
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              _searchQuery.isEmpty
                                                  ? 'Belum ada data guru juri.'
                                                  : 'Guru tidak ditemukan.',
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final totalItems = filtered.length;

                            final totalPages =
                                (totalItems / _itemsPerPage)
                                    .ceil()
                                    .clamp(1, 9999);

                            final safePage =
                                _currentPage.clamp(1, totalPages);

                            final startIndex =
                                (safePage - 1) * _itemsPerPage;

                            final endIndex =
                                (startIndex + _itemsPerPage)
                                    .clamp(0, totalItems);

                            final paginatedList =
                                filtered.sublist(
                              startIndex,
                              endIndex,
                            );

                            return RefreshIndicator(
                              onRefresh: _refreshGuru,
                              color: purple,
                              child: ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(
                                  bottom: 12,
                                ),
                                itemCount: paginatedList.length,
                                itemBuilder: (context, index) {
                                  return _cardGuru(
                                    paginatedList[index],
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),

                      // PAGINATION
                      FutureBuilder<
                          List<Map<String, dynamic>>>(
                        future: _futureGuru,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const SizedBox.shrink();
                          }

                          final filtered =
                              _prosesData(snapshot.data!);

                          final totalPages =
                              (filtered.length / _itemsPerPage)
                                  .ceil()
                                  .clamp(1, 9999);

                          if (_currentPage > totalPages) {
                            WidgetsBinding.instance
                                .addPostFrameCallback((_) {
                              if (mounted &&
                                  _currentPage > totalPages) {
                                setState(() {
                                  _currentPage = totalPages;
                                });
                              }
                            });
                          }

                          return _pagination(filtered.length);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
