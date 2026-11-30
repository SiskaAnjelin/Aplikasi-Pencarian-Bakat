
 // ------------------------------------------------------------------
 // HALAMAN: DAFTAR BAKAT SISWA
 // Menampilkan daftar bakat yang telah diajukan oleh siswa.
 // Data diambil dari tabel siswa, pengajuan_bakat, dan bakat
 // menggunakan Supabase.
 // Menyediakan pencarian, filter kategori, status pengajuan,
 // navigasi detail bakat, serta tombol tambah bakat.
 // Gambar bakat menggunakan asset lokal dari assets/images
 // dengan pencocokan nama file dan fallback jika gambar tidak ditemukan.
 // ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'detail_bakat_page.dart';
import 'tambah_bakat_page.dart';

// ------------------------------------------------------------------
// MODEL: TALENT ITEM
// Menyimpan informasi bakat yang ditampilkan pada halaman.
// ------------------------------------------------------------------

class TalentItem {
  final String idBakat;
  final String namaBakat;
  final String kategori;
  final String deskripsi;
  final String status;
  final String gambar;

  const TalentItem({
    required this.idBakat,
    required this.namaBakat,
    required this.kategori,
    required this.deskripsi,
    required this.status,
    required this.gambar,
  });
}

// ------------------------------------------------------------------
// HALAMAN DAFTAR BAKAT
// ------------------------------------------------------------------

class DaftarBakatPage extends StatefulWidget {
  const DaftarBakatPage({super.key});

  @override
  State<DaftarBakatPage> createState() => _DaftarBakatPageState();
}

class _DaftarBakatPageState extends State<DaftarBakatPage> {
  // Koneksi Supabase
  final supabase = Supabase.instance.client;

  // Controller pencarian
  final TextEditingController _searchController =
      TextEditingController();

  // Palet warna Niskala
  static const Color purple = Color(0xFF6C63FF);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color yellow = Color(0xFFFFC857);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color backgroundColor = Color(0xFFF5F5FA);

  // Data bakat
  List<TalentItem> _daftarBakat = [];

  // Filter kategori
  String _kategoriTerpilih = 'Semua';

  // Status loading
  bool _isLoading = true;

  // Pesan error
  String? _errorMessage;

  // Daftar kategori bakat
  final List<String> _kategori = [
    'Semua',
    'Seni',
    'Akademik',
    'Olahraga',
    'Teknologi',
    'Lainnya',
  ];

  // ------------------------------------------------------------------
  // INIT STATE
  // Mengambil data bakat saat halaman pertama kali dibuka.
  // ------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // NORMALISASI NAMA
  // Menyamakan huruf besar, spasi, dan underscore agar nama bakat
  // lebih mudah dicocokkan dengan nama file gambar.
  // ------------------------------------------------------------------

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_-]+'), '');
  }

  // ------------------------------------------------------------------
  // MENGAMBIL GAMBAR BERDASARKAN NAMA BAKAT
  // Nama file disesuaikan dengan file asli pada assets/images.
  // ------------------------------------------------------------------

  String _getGambar(String nama) {
    final key = _normalize(nama);

    const Map<String, String> gambarBakat = {
      'menggambar': 'assets/images/menggambar.jpg',
      'menyanyi': 'assets/images/menyanyi.jpg',
      'menari': 'assets/images/menari.jpeg',
      'dance': 'assets/images/dance.jpeg',

      // Nama file mengikuti folder assets yang sebenarnya
      'desaingrafis': 'assets/images/desain grafis.jpeg',
      'fotografi': 'assets/images/fotografi.jpeg',

      'teater': 'assets/images/teater.jpeg',
      'sains': 'assets/images/sains.jpeg',
      'matematika': 'assets/images/matematika.jpg',
      'coding': 'assets/images/coding.jpg',

      // Gambar tambahan dari folder assets
      'biologi': 'assets/images/biologi.jpeg',
      'bahasamandarin': 'assets/images/bahasa mandarin.jpeg',
      'karyailmiah': 'assets/images/karya ilmiah.jpeg',
      'kimia': 'assets/images/kimia.jpeg',
    };

    return gambarBakat[key] ?? '';
  }

  // ------------------------------------------------------------------
  // MENGAMBIL DATA BAKAT DARI SUPABASE
  //
  // 1. Mengambil data siswa berdasarkan user_id.
  // 2. Mengambil pengajuan_bakat berdasarkan id_siswa.
  // 3. Mengambil detail bakat berdasarkan id_bakat.
  // 4. Menampilkan data bakat beserta status pengajuan.
  // ------------------------------------------------------------------

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      debugPrint('UID LOGIN: ${user.id}');

      // 1. Mengambil data siswa
      final siswa = await supabase
          .from('siswa')
          .select('id_siswa, user_id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (siswa == null) {
        throw Exception('Data siswa tidak ditemukan.');
      }

      final idSiswa = siswa['id_siswa'];

      debugPrint('ID SISWA: $idSiswa');

      // 2. Mengambil daftar pengajuan bakat
      final pengajuan = await supabase
          .from('pengajuan_bakat')
          .select('id_bakat, status')
          .eq('id_siswa', idSiswa);

      debugPrint('DATA PENGAJUAN: $pengajuan');

      final List<TalentItem> hasil = [];

      // 3. Mengambil detail setiap bakat
      for (final item in pengajuan) {
        final idBakat = item['id_bakat'];

        if (idBakat == null) continue;

        final bakat = await supabase
            .from('bakat')
            .select(
              'id_bakat, nama_bakat, deskripsi, kategori',
            )
            .eq('id_bakat', idBakat)
            .maybeSingle();

        if (bakat == null) continue;

        final namaBakat =
            bakat['nama_bakat']?.toString() ?? 'Tanpa Nama';

        final kategori =
            bakat['kategori']?.toString() ?? 'Lainnya';

        final deskripsi =
            bakat['deskripsi']?.toString() ?? '';

        final status =
            item['status']?.toString() ?? 'Dalam Proses';

        // 4. Memasukkan data ke dalam daftar
        hasil.add(
          TalentItem(
            idBakat: idBakat.toString(),
            namaBakat: namaBakat,
            kategori: kategori,
            deskripsi: deskripsi,
            status: status,
            gambar: _getGambar(namaBakat),
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _daftarBakat = hasil;
        _isLoading = false;
      });

      debugPrint('JUMLAH BAKAT: ${hasil.length}');
    } catch (e) {
      debugPrint('ERROR DAFTAR BAKAT: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  // ------------------------------------------------------------------
  // FILTER DATA BAKAT
  // Menyesuaikan hasil berdasarkan pencarian dan kategori.
  // ------------------------------------------------------------------

  List<TalentItem> get _filteredBakat {
    final keyword = _searchController.text.toLowerCase().trim();

    return _daftarBakat.where((item) {
      final cocokKategori = _kategoriTerpilih == 'Semua' ||
          item.kategori.toLowerCase() ==
              _kategoriTerpilih.toLowerCase();

      final cocokPencarian =
          item.namaBakat.toLowerCase().contains(keyword) ||
          item.kategori.toLowerCase().contains(keyword) ||
          item.status.toLowerCase().contains(keyword);

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  // ------------------------------------------------------------------
  // WARNA STATUS
  // ------------------------------------------------------------------

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'unggul':
        return const Color(0xFF75C9A5);

      case 'berkembang':
        return const Color(0xFF6C63FF);

      case 'potensial':
        return const Color(0xFFFFC857);

      case 'dalam proses':
        return const Color(0xFF69A9E8);

      case 'diterima':
        return const Color(0xFF75C9A5);

      case 'ditolak':
        return const Color(0xFFF28B91);

      default:
        return const Color(0xFF9E9E9E);
    }
  }

  // ------------------------------------------------------------------
  // WIDGET GAMBAR
  // Menampilkan gambar lokal dan gambar pengganti jika asset gagal.
  // ------------------------------------------------------------------

  Widget _gambarDefault() {
    return Container(
      color: lightPurple,
      alignment: Alignment.center,
      child: const Icon(
        Icons.auto_awesome,
        size: 42,
        color: purple,
      ),
    );
  }

  Widget _buildGambar(String path) {
    if (path.isEmpty) {
      return _gambarDefault();
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('GAMBAR TIDAK DITEMUKAN: $path');
        return _gambarDefault();
      },
    );
  }

  // ------------------------------------------------------------------
  // NAVIGASI DETAIL BAKAT
  // ------------------------------------------------------------------

  void _openDetail(TalentItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailBakatPage(
          idBakat: item.idBakat,
          status: item.status,
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // NAVIGASI TAMBAH BAKAT
  // ------------------------------------------------------------------

  void _openTambahBakat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahBakatPage(),
      ),
    ).then((_) {
      _loadData();
    });
  }

  // ------------------------------------------------------------------
  // WIDGET KARTU BAKAT
  // ------------------------------------------------------------------

  Widget _buildTalentCard(TalentItem item) {
    final statusColor = _statusColor(item.status);

    return InkWell(
      onTap: () => _openDetail(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: lightPurple,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Gambar bakat
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 88,
                height: 88,
                child: _buildGambar(item.gambar),
              ),
            ),

            const SizedBox(width: 13),

            // Informasi bakat
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.namaBakat,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    item.kategori,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            const Icon(
              Icons.chevron_right_rounded,
              color: purple,
              size: 23,
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // WIDGET FILTER KATEGORI
  // ------------------------------------------------------------------

  Widget _buildKategori() {
    return SizedBox(
      height: 39,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _kategori.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (context, index) {
          final kategori = _kategori[index];
          final selected = _kategoriTerpilih == kategori;

          return GestureDetector(
            onTap: () {
              setState(() {
                _kategoriTerpilih = kategori;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: selected ? purple : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: selected ? purple : lightPurple,
                ),
              ),
              child: Text(
                kategori,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : darkPurple,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------------
  // WIDGET KETIKA DATA KOSONG
  // ------------------------------------------------------------------

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 55),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              size: 55,
              color: purple.withOpacity(0.6),
            ),

            const SizedBox(height: 14),

            const Text(
              'Belum Ada Bakat',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'Silakan tambahkan bakat yang kamu miliki.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // BUILD HALAMAN UTAMA
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Daftar Bakat',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),
        iconTheme: const IconThemeData(
          color: darkPurple,
        ),
      ),

      body: RefreshIndicator(
        color: purple,
        onRefresh: _loadData,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul halaman
                    const Text(
                      'Kenali Potensimu!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: darkPurple,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Lihat dan pantau perkembangan bakat yang '
                      'telah kamu ajukan.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Kolom pencarian
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari bakat...',
                        hintStyle: const TextStyle(fontSize: 12),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: purple,
                          size: 20,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Filter kategori
                    const Text(
                      'Kategori Bakat',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildKategori(),

                    const SizedBox(height: 22),

                    // Judul daftar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bakat Saya',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: darkPurple,
                          ),
                        ),

                        Text(
                          '${_filteredBakat.length} Bakat',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Kondisi loading, error, kosong, atau data
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 55),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: purple,
                          ),
                        ),
                      )
                    else if (_errorMessage != null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 40,
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 40,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.red,
                                ),
                              ),

                              const SizedBox(height: 12),

                              ElevatedButton(
                                onPressed: _loadData,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_filteredBakat.isEmpty)
                      _emptyState()
                    else
                      ..._filteredBakat.map(
                        (item) => _buildTalentCard(item),
                      ),

                    const SizedBox(height: 20),

                    // Tombol tambah bakat
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _openTambahBakat,
                        icon: const Icon(
                          Icons.add_circle_outline,
                          size: 19,
                        ),
                        label: const Text(
                          'Tambah Bakat',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
