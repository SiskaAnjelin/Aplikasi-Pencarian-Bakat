
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'detail_bakat_page.dart';

// ==========================================================
// MODEL TALENT ITEM
// ==========================================================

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

// ==========================================================
// HALAMAN DAFTAR BAKAT SISWA
// ==========================================================

class DaftarBakatPage extends StatefulWidget {
  const DaftarBakatPage({super.key});

  @override
  State<DaftarBakatPage> createState() => _DaftarBakatPageState();
}

class _DaftarBakatPageState extends State<DaftarBakatPage> {
  final supabase = Supabase.instance.client;

  final TextEditingController _searchController =
      TextEditingController();

  // WARNA TEMA
  static const Color purple = Color(0xFF6C63FF);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color yellow = Color(0xFFFFC857);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color backgroundColor = Color(0xFFF5F5FA);

  List<TalentItem> _daftarBakat = [];

  String _kategoriTerpilih = 'Semua';

  bool _isLoading = true;

  String? _errorMessage;

  final List<String> _kategori = [
    'Semua',
    'Seni',
    'Akademik',
    'Olahraga',
    'Teknologi',
    'Lainnya',
  ];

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

  // ==========================================
  // PEMETAAN FOTO BAKAT FLEKSIBEL
  // ==========================================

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

  // ==========================================================
  // MENGAMBIL DATA BAKAT DARI SUPABASE
  // ==========================================================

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

      // Mengambil data siswa
      final siswa = await supabase
          .from('siswa')
          .select('id_siswa, user_id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (siswa == null) {
        throw Exception('Data siswa tidak ditemukan.');
      }

      final idSiswa = siswa['id_siswa'];

      // Mengambil pengajuan bakat
      final pengajuan = await supabase
          .from('pengajuan_bakat')
          .select('id_bakat, status')
          .eq('id_siswa', idSiswa);

      final List<TalentItem> hasil = [];

      // Mengambil detail bakat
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

  // ==========================================================
  // FILTER PENCARIAN DAN KATEGORI
  // ==========================================================

  List<TalentItem> get _filteredBakat {
    final keyword =
        _searchController.text.toLowerCase().trim();

    return _daftarBakat.where((item) {
      final cocokKategori =
          _kategoriTerpilih == 'Semua' ||
          item.kategori.toLowerCase() ==
              _kategoriTerpilih.toLowerCase();

      final cocokPencarian =
          item.namaBakat.toLowerCase().contains(keyword) ||
          item.kategori.toLowerCase().contains(keyword) ||
          item.status.toLowerCase().contains(keyword);

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  // ==========================================================
  // WARNA STATUS
  // ==========================================================

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'unggul':
        return const Color(0xFF75C9A5);

      case 'berkembang':
        return const Color(0xFF6C63FF);

      case 'potensial':
        return const Color(0xFFFFC857);

      case 'dalam proses':
      case 'menunggu':
        return const Color(0xFF69A9E8);

      case 'disetujui':
      case 'diterima':
        return const Color(0xFF75C9A5);

      case 'ditolak':
        return const Color(0xFFF28B91);

      default:
        return const Color(0xFF9E9E9E);
    }
  }

  // ==========================================================
  // GAMBAR DEFAULT
  // ==========================================================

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

  // ==========================================================
  // NAVIGASI DETAIL BAKAT
  // ==========================================================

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

  // ==========================================================
  // KARTU BAKAT
  // ==========================================================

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
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 88,
                height: 88,
                child: _buildGambar(item.gambar),
              ),
            ),

            const SizedBox(width: 13),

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

  // ==========================================================
  // FILTER KATEGORI
  // ==========================================================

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

  // ==========================================================
  // DATA KOSONG
  // ==========================================================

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
              'Belum ada bakat yang diajukan.',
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

  // ==========================================================
  // ITEM BOTTOM NAVIGATION
  // ==========================================================

  Widget _navItem(
    IconData icon,
    String label,
    int index,
  ) {
    final bool active = index == 1;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(
                context,
                '/dashboard_siswa',
              );
              break;

            case 1:
              break;

            case 2:
              Navigator.pushReplacementNamed(
                context,
                '/riwayat_bakat',
              );
              break;

            case 3:
              Navigator.pushReplacementNamed(
                context,
                '/profil_siswa',
              );
              break;
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 19,
              color: active ? purple : Colors.grey.shade400,
            ),

            const SizedBox(height: 3),

            Text(
              label,
              maxLines: 1,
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
    );
  }

  // ==========================================================
  // TAMPILAN UTAMA
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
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
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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

                // PENCARIAN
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

                // FILTER KATEGORI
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

                // DAFTAR BAKAT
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

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),

      // ======================================================
      // BOTTOM NAVIGATION BAR
      // ======================================================

      bottomNavigationBar: Container(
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
            _navItem(
              Icons.home_filled,
              'Beranda',
              0,
            ),

            _navItem(
              Icons.library_books_outlined,
              'Bakat',
              1,
            ),

            _navItem(
              Icons.history_rounded,
              'Riwayat',
              2,
            ),

            _navItem(
              Icons.person_outline,
              'Profil',
              3,
            ),
          ],
        ),
      ),
    );
  }
}
