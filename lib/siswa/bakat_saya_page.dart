
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BakatSayaPage extends StatefulWidget {
  const BakatSayaPage({super.key});

  @override
  State<BakatSayaPage> createState() => _BakatSayaPageState();
}

class _BakatSayaPageState extends State<BakatSayaPage> {
  final supabase = Supabase.instance.client;

  // 0: Semua, 1: Seni, 2: Akademik
  int _selectedTab = 0;

  late Future<List<Map<String, dynamic>>> _bakatFuture;

  // Warna tema Niskala.
  static const Color purple = Color(0xFF6C63FF);
  static const Color dark = Color(0xFF1A1A2E);
  static const Color background = Color(0xFFF8F9FC);

  @override
  void initState() {
    super.initState();
    _bakatFuture = _ambilBakatSaya();
  }

  // ------------------------------------------------------------------
  // 1. MENGAMBIL DATA BAKAT SISWA DARI SUPABASE
  // ------------------------------------------------------------------

  Future<List<Map<String, dynamic>>> _ambilBakatSaya() async {
    final user = supabase.auth.currentUser;

    if (user == null) return [];

    try {
      // Mencari ID siswa yang sedang login.
      final siswa = await supabase
          .from('siswa')
          .select('id_siswa')
          .eq('user_id', user.id)
          .maybeSingle();

      if (siswa == null) return [];

      // Mengambil riwayat pengajuan beserta informasi bakat.
      final dataPengajuan = await supabase
          .from('pengajuan_bakat')
          .select(
            'id_pengajuan, status, tanggal_pengajuan, rekomendasi, '
            'bakat:id_bakat(nama_bakat, kategori, deskripsi)',
          )
          .eq('id_siswa', siswa['id_siswa'])
          .order(
            'tanggal_pengajuan',
            ascending: false,
          );

      final List<Map<String, dynamic>> hasil = [];

      for (final item in dataPengajuan) {
        final bakat = item['bakat'] is Map
            ? Map<String, dynamic>.from(item['bakat'])
            : <String, dynamic>{};

        final nama = (bakat['nama_bakat'] ?? 'Bakat').toString();

        hasil.add({
          'id_pengajuan': item['id_pengajuan'],
          'nama': nama,
          'kategori': bakat['kategori'] ?? 'Umum',
          'status': item['status'] ?? 'Menunggu',
          'deskripsi': bakat['deskripsi'] ?? '',
          'rekomendasi': item['rekomendasi'] ?? '',
          'gambar': _getGambar(nama),
        });
      }

      return hasil;
    } catch (e) {
      debugPrint('Error mengambil bakat saya: $e');
      rethrow;
    }
  }

  // ------------------------------------------------------------------
  // 2. PEMETAAN FOTO BAKAT DARI ASSETS
  // ------------------------------------------------------------------

  String _getGambar(String nama) {
    final key = nama.trim().toLowerCase();

    if (key.contains('gambar') || key.contains('lukis')) {
      return 'assets/images/menggambar.jpg';
    }
    if (key.contains('nyanyi') || key.contains('vokal') || key.contains('musik')) {
      return 'assets/images/menyanyi.jpg';
    }
    if (key.contains('tari') || key.contains('menari')) {
      return 'assets/images/menari.jpeg';
    }
    if (key.contains('dance')) {
      return 'assets/images/dance.jpeg';
    }
    if (key.contains('desain')) {
      return 'assets/images/desain grafis.jpeg';
    }
    if (key.contains('foto')) {
      return 'assets/images/fotografi.jpeg';
    }
    if (key.contains('teater') || key.contains('drama') || key.contains('akting')) {
      return 'assets/images/teater.jpeg';
    }
    if (key.contains('kimia')) {
      return 'assets/images/kimia.jpeg';
    }
    if (key.contains('biologi')) {
      return 'assets/images/biologi.jpeg';
    }
    if (key.contains('sains') || key.contains('ipa')) {
      return 'assets/images/sains.jpeg';
    }
    if (key.contains('matematika')) {
      return 'assets/images/matematika.jpg';
    }
    if (key.contains('web')) {
      return 'assets/images/pengembangan web.jpg';
    }
    if (key.contains('coding') || key.contains('pemrograman') || key.contains('rpl')) {
      return 'assets/images/coding.jpg';
    }
    if (key.contains('mandarin')) {
      return 'assets/images/bahasa mandarin.jpeg';
    }
    if (key.contains('ilmiah') || key.contains('karya')) {
      return 'assets/images/karya ilmiah.jpeg';
    }

    return 'assets/images/menggambar.jpg';
  }

  // ------------------------------------------------------------------
  // 3. REFRESH DATA
  // ------------------------------------------------------------------

  Future<void> _refresh() async {
    final future = _ambilBakatSaya();

    setState(() {
      _bakatFuture = future;
    });

    await future;
  }

  // ------------------------------------------------------------------
  // 4. FILTER KATEGORI
  // ------------------------------------------------------------------

  List<Map<String, dynamic>> _filterBakat(
    List<Map<String, dynamic>> list,
  ) {
    if (_selectedTab == 0) return list;

    final kategori = _selectedTab == 1 ? 'seni' : 'akademik';

    return list.where((bakat) {
      final kat = (bakat['kategori'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      return kat.contains(kategori);
    }).toList();
  }

  // ------------------------------------------------------------------
  // 5. WIDGET FOTO BAKAT
  // ------------------------------------------------------------------

  Widget _buildGambarBakat(String gambar) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: purple.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset(
          gambar,
          width: 58,
          height: 58,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Jika foto utama gagal, gunakan foto default.
            return Image.asset(
              'assets/images/menggambar.jpg',
              width: 58,
              height: 58,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.expand();
              },
            );
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // 6. TAMPILAN UTAMA
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: dark,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bakat Saya',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(
              Icons.refresh,
              color: purple,
            ),
          ),
        ],
      ),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _bakatFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: purple,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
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
                      'Gagal memuat data bakat.',
                      style: TextStyle(
                        color: dark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refresh,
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

          final allBakat = snapshot.data ?? [];
          final displayedBakat = _filterBakat(allBakat);

          return Column(
            children: [
              // FILTER KATEGORI.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  15,
                  16,
                  12,
                ),
                child: Row(
                  children: [
                    _buildTab('Semua', 0),
                    const SizedBox(width: 8),
                    _buildTab('Seni', 1),
                    const SizedBox(width: 8),
                    _buildTab('Akademik', 2),
                  ],
                ),
              ),

              // JUMLAH BAKAT.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  0,
                  18,
                  10,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${displayedBakat.length} Bakat Ditemukan',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF777777),
                    ),
                  ),
                ),
              ),

              // DAFTAR BAKAT.
              Expanded(
                child: displayedBakat.isEmpty
                    ? RefreshIndicator(
                        color: purple,
                        onRefresh: _refresh,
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
                                      Icons.stars_outlined,
                                      size: 55,
                                      color: Colors.grey.shade300,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      allBakat.isEmpty
                                          ? 'Anda belum mengajukan bakat apapun.\nKlik tombol Tambah Bakat untuk memulai!'
                                          : 'Tidak ada bakat pada kategori ini.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: purple,
                        onRefresh: _refresh,
                        child: ListView.builder(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          itemCount: displayedBakat.length,
                          itemBuilder: (context, index) {
                            final bakat = displayedBakat[index];

                            return _buildCardBakat(bakat);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_filled, 'Beranda', () {
                Navigator.pushReplacementNamed(context, '/dashboard_siswa');
              }, false),
              _buildNavItem(Icons.library_books_outlined, 'Bakat', () {
                Navigator.pushReplacementNamed(context, '/daftar_bakat');
              }, false),
              _buildNavItem(Icons.more_horiz_rounded, 'Detail', () {
                Navigator.pushNamed(context, '/detail_jadwal_siswa');
              }, false),
              _buildNavItem(Icons.person_outline, 'Profil', () {
                Navigator.pushReplacementNamed(context, '/profil_siswa');
              }, false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    VoidCallback? onTap,
    bool active,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 21,
            color: active ? purple : Colors.grey.shade400,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: active ? purple : Colors.grey.shade400,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // 7. TAB FILTER
  // ------------------------------------------------------------------

  Widget _buildTab(String title, int index) {
    final bool active = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? purple : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? purple : Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : dark,
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // 8. KARTU BAKAT
  // ------------------------------------------------------------------

  Widget _buildCardBakat(Map<String, dynamic> bakat) {
    final String nama = (bakat['nama'] ?? 'Bakat').toString();

    final String kategori =
        (bakat['kategori'] ?? 'Umum').toString();

    final String status =
        (bakat['status'] ?? 'Menunggu').toString();

    final String gambar =
        (bakat['gambar'] ?? _getGambar(nama)).toString();

    Color statusColor;
    Color statusBgColor;

    if (status.toLowerCase().contains('unggul') ||
        status.toLowerCase().contains('terima') ||
        status.toLowerCase().contains('setuju')) {
      statusColor = const Color(0xFF2E7D32);
      statusBgColor = const Color(0xFFE8F5E9);
    } else if (status.toLowerCase().contains('proses')) {
      statusColor = const Color(0xFFE65100);
      statusBgColor = const Color(0xFFFFF3E0);
    } else {
      statusColor = const Color(0xFF1565C0);
      statusBgColor = const Color(0xFFE3F2FD);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // FOTO BAKAT DARI ASSETS.
          _buildGambarBakat(gambar),

          const SizedBox(width: 12),

          // INFORMASI BAKAT.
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
                    color: dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kategori: $kategori',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // STATUS PENGAJUAN.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
