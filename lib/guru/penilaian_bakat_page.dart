
// ------------------------------------------------------------------
// HALAMAN: PENILAIAN BAKAT SISWA (GURU JURI)
// Menampilkan daftar pengajuan bakat siswa yang perlu dinilai oleh juri.
// Guru dapat memfilter status (Menunggu, Dalam Proses, Disetujui, Ditolak),
// melihat detail portofolio bakat, serta memberikan nilai dan rekomendasi.
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PenilaianBakatPage extends StatefulWidget {
  const PenilaianBakatPage({super.key});

  @override
  State<PenilaianBakatPage> createState() =>
      _PenilaianBakatPageState();
}

class _PenilaianBakatPageState extends State<PenilaianBakatPage> {
  // Palet warna antarmuka
  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF29264F);

  final supabase = Supabase.instance.client;

  int _selectedTab = 0; // 0: Semua, 1: Menunggu, 2: Dalam Proses, 3: Disetujui, 4: Ditolak

  // Penampung data pengajuan bakat yang digabung dengan data siswa & bakat
  late Future<List<Map<String, dynamic>>> _dataFuture;

  final List<String> _tabs = [
    'Semua',
    'Menunggu',
    'Dalam Proses',
    'Disetujui',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    _dataFuture = _ambilDataPenilaian();
  }

  // ------------------------------------------------------------------
  // 1. QUERY SUPABASE: Ambil seluruh pengajuan bakat + gabungkan siswa & bakat
  // ------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> _ambilDataPenilaian() async {
    try {
      // 1. Ambil data pengajuan bakat diurutkan dari yang terbaru
      final pengajuan = await supabase
          .from('pengajuan_bakat')
          .select()
          .order('tanggal_pengajuan', ascending: false);

      // 2. Ambil master data siswa untuk nama, kelas, dan foto
      final siswa = await supabase
          .from('siswa')
          .select('id_siswa, nama_siswa, kelas, foto_profil');

      // 3. Ambil master data bakat untuk nama bakat dan kategori
      final bakat = await supabase
          .from('bakat')
          .select('id_bakat, nama_bakat, kategori');

      debugPrint('JUMLAH PENGAJUAN: ${pengajuan.length}');
      debugPrint('DATA PENGAJUAN: $pengajuan');

      final siswaById = {
        for (final item in siswa)
          item['id_siswa'].toString(): item,
      };

      final bakatById = {
        for (final item in bakat)
          item['id_bakat'].toString(): item,
      };

      final hasil = <Map<String, dynamic>>[];

      // 4. Gabungkan informasi ke dalam satu objek map per pengajuan
      for (final item in pengajuan) {
        final dataSiswa =
            siswaById[item['id_siswa'].toString()];

        final dataBakat =
            bakatById[item['id_bakat'].toString()];

        hasil.add({
          ...item,
          'nama_siswa':
              dataSiswa?['nama_siswa'] ?? 'Siswa tidak ditemukan',
          'kelas':
              dataSiswa?['kelas'] ?? 'Kelas belum tersedia',
          'foto_profil': dataSiswa?['foto_profil'],
          'nama_bakat':
              dataBakat?['nama_bakat'] ?? 'Bakat tidak ditemukan',
          'kategori':
              dataBakat?['kategori'] ?? 'Kategori belum tersedia',
        });
      }

      debugPrint('TOTAL DATA DITAMPILKAN: ${hasil.length}');

      return hasil;
    } catch (e) {
      debugPrint('ERROR AMBIL DATA PENILAIAN: $e');
      rethrow;
    }
  }

  // ==========================================
  // REFRESH DATA
  // ==========================================

  // Memuat ulang data penilaian dari Supabase
  Future<void> _refreshData() async {
    final futureBaru = _ambilDataPenilaian();

    setState(() {
      _dataFuture = futureBaru;
    });

    await futureBaru;
  }

  // ==========================================
  // NORMALISASI STATUS
  // ==========================================

  // Menyamakan penulisan status agar filter tab bisa cocok (lowercase)
  String _normalisasiStatus(dynamic value) {
    final status = value?.toString().toLowerCase().trim() ?? '';

    switch (status) {
      case 'pending':
      case 'menunggu':
        return 'menunggu';

      case 'dalam proses':
      case 'diproses':
        return 'dalam proses';

      case 'disetujui':
      case 'diterima':
        return 'disetujui';

      case 'ditolak':
        return 'ditolak';

      default:
        return status;
    }
  }

  // ==========================================
  // FILTER DATA
  // ==========================================

  // Filter berdasarkan tab yang aktif; tab 0 = tampilkan semua
  List<Map<String, dynamic>> _filterData(
    List<Map<String, dynamic>> data,
  ) {
    if (_selectedTab == 0) {
      return data;
    }

    final statusDipilih = [
      '',
      'menunggu',
      'dalam proses',
      'disetujui',
      'ditolak',
    ][_selectedTab];

    return data.where((item) {
      return _normalisasiStatus(item['status']) == statusDipilih;
    }).toList();
  }

  // ==========================================
  // WARNA & LABEL STATUS
  // ==========================================

  // Warna dot/badge sesuai status pengajuan
  Color _warnaStatus(String status) {
    switch (_normalisasiStatus(status)) {
      case 'menunggu':
        return Colors.orange;

      case 'dalam proses':
        return Colors.blue;

      case 'disetujui':
        return Colors.green;

      case 'ditolak':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  // Label yang ditampilkan pada badge status
  String _labelStatus(String status) {
    switch (_normalisasiStatus(status)) {
      case 'menunggu':
        return 'Menunggu';

      case 'dalam proses':
        return 'Dalam Proses';

      case 'disetujui':
        return 'Disetujui';

      case 'ditolak':
        return 'Ditolak';

      default:
        return status.isEmpty ? 'Belum ada status' : status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 55,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: darkPurple,
            size: 19,
          ),
        ),
        title: const Text(
          'Penilaian Bakat',
          style: TextStyle(
            color: darkPurple,
            fontSize: 16,
            fontWeight: FontWeight.w600,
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
      body: Column(
        children: [
          // Tab filter status pengajuan
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: _buildTab(_tabs[index], index),
                  );
                }),
              ),
            ),
          ),

          // Daftar pengajuan bakat berdasarkan filter tab
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _dataFuture,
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
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 38,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Gagal mengambil data dari Supabase',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _refreshData,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final semuaData = snapshot.data ?? [];
                final filteredData = _filterData(semuaData);

                if (semuaData.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada pengajuan bakat',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  );
                }

                if (filteredData.isEmpty) {
                  return Center(
                    child: Text(
                      'Tidak ada pengajuan ${_tabs[_selectedTab].toLowerCase()}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${filteredData.length} pengajuan ditemukan',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Expanded(
                      child: RefreshIndicator(
                        color: purple,
                        onRefresh: _refreshData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          itemCount: filteredData.length,
                          itemBuilder: (context, index) {
                            return _buildPengajuanCard(
                              filteredData[index],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB FILTER
  // ==========================================

  // Tampilan tombol tab filter, aktif = ungu, tidak aktif = putih
  Widget _buildTab(String label, int index) {
    final selected = _selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? purple : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? purple : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CARD PENGAJUAN
  // ==========================================

  // Kartu ringkasan tiap pengajuan: foto, nama, bakat, kelas, dan badge status
  Widget _buildPengajuanCard(Map<String, dynamic> item) {
    final nama = item['nama_siswa']?.toString() ?? '-';
    final bakat = item['nama_bakat']?.toString() ?? '-';
    final kelas = item['kelas']?.toString() ?? '-';

    final statusAsli = item['status']?.toString() ?? '';
    final status = _labelStatus(statusAsli);
    final statusColor = _warnaStatus(statusAsli);

    final foto = item['foto_profil']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Foto atau inisial siswa
          ClipOval(
            child: Container(
              width: 46,
              height: 46,
              color: const Color(0xFFE8E7FF),
              child: foto.isNotEmpty
                  ? Image.network(
                      foto,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildAvatar(nama);
                      },
                    )
                  : _buildAvatar(nama),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$bakat • $kelas',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 6),
                // Badge status pengajuan
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 9,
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
            Icons.chevron_right,
            color: Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // AVATAR INISIAL
  // ==========================================

  // Tampilan fallback jika foto profil tidak tersedia
  Widget _buildAvatar(String nama) {
    return Center(
      child: Text(
        nama.isNotEmpty ? nama[0].toUpperCase() : '?',
        style: const TextStyle(
          color: purple,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
