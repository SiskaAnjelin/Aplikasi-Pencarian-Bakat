// ------------------------------------------------------------------
// HALAMAN: PENILAIAN BAKAT SISWA (GURU JURI)
// Menampilkan pengajuan bakat berdasarkan siswa yang dipilih.
// Dilengkapi filter status, foto profil, dan refresh data.
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PenilaianBakatPage extends StatefulWidget {
  // ID siswa yang dipilih dari halaman Data Siswa.
  final String? idSiswa;

  const PenilaianBakatPage({
    super.key,
    this.idSiswa,
  });

  @override
  State<PenilaianBakatPage> createState() =>
      _PenilaianBakatPageState();
}

class _PenilaianBakatPageState extends State<PenilaianBakatPage> {
  // WARNA
  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color background = Color(0xFFF8F9FC);

  final supabase = Supabase.instance.client;

  int _selectedTab = 0;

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

  // ==========================================
  // AMBIL DATA PENILAIAN DARI SUPABASE
  // ==========================================

  Future<List<Map<String, dynamic>>> _ambilDataPenilaian() async {
    try {
      // 1. Ambil pengajuan sesuai siswa yang dipilih.
      final pengajuan = widget.idSiswa != null
          ? await supabase
              .from('pengajuan_bakat')
              .select()
              .eq('id_siswa', widget.idSiswa!)
              .order('tanggal_pengajuan', ascending: false)
          : await supabase
              .from('pengajuan_bakat')
              .select()
              .order('tanggal_pengajuan', ascending: false);

      if (pengajuan.isEmpty) {
        return [];
      }

      // 2. Ambil data siswa.
      final siswa = await supabase
          .from('siswa')
          .select('id_siswa, nama_siswa, kelas, foto_profil');

      // 3. Ambil data master bakat.
      final bakat = await supabase
          .from('bakat')
          .select('id_bakat, nama_bakat, kategori');

      // 4. Buat pencarian berdasarkan ID.
      final siswaById = {
        for (final item in siswa)
          item['id_siswa'].toString(): item,
      };

      final bakatById = {
        for (final item in bakat)
          item['id_bakat'].toString(): item,
      };

      // 5. Gabungkan seluruh data.
      final hasil = <Map<String, dynamic>>[];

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

          'foto_profil':
              dataSiswa?['foto_profil'],

          'nama_bakat':
              dataBakat?['nama_bakat'] ?? 'Bakat tidak ditemukan',

          'kategori':
              dataBakat?['kategori'] ?? 'Kategori belum tersedia',
        });
      }

      debugPrint('ID SISWA DIPILIH: ${widget.idSiswa}');
      debugPrint('TOTAL PENGAJUAN: ${hasil.length}');

      return hasil;
    } catch (e) {
      debugPrint('ERROR AMBIL DATA PENILAIAN: $e');
      rethrow;
    }
  }

  // ==========================================
  // REFRESH DATA
  // ==========================================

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
      return _normalisasiStatus(item['status']) ==
          statusDipilih;
    }).toList();
  }

  // ==========================================
  // WARNA STATUS
  // ==========================================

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

  // ==========================================
  // LABEL STATUS
  // ==========================================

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
        return status.isEmpty
            ? 'Belum ada status'
            : status;
    }
  }

  // ==========================================
  // FOTO PROFIL SISWA
  // ==========================================

  Widget _buildFoto(String? foto, String nama) {
    final url = foto?.trim() ?? '';

    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: lightPurple,
        border: Border.all(
          color: lightPurple,
          width: 2,
        ),
      ),
      child: ClipOval(
        child: url.isNotEmpty
            ? Image.network(
                url,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (context, error, stackTrace) {
                  return _buildAvatar(nama);
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: purple,
                      ),
                    ),
                  );
                },
              )
            : _buildAvatar(nama),
      ),
    );
  }

  // ==========================================
  // AVATAR DEFAULT
  // ==========================================

  Widget _buildAvatar(String nama) {
    return Container(
      color: lightPurple,
      alignment: Alignment.center,
      child: Text(
        nama.isNotEmpty ? nama[0].toUpperCase() : '?',
        style: const TextStyle(
          color: purple,
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================
  // TAB FILTER
  // ==========================================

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
          horizontal: 14,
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
            fontSize: 11,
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

  Widget _buildPengajuanCard(Map<String, dynamic> item) {
    final nama = item['nama_siswa']?.toString() ?? '-';
    final bakat = item['nama_bakat']?.toString() ?? '-';
    final kelas = item['kelas']?.toString() ?? '-';

    final statusAsli = item['status']?.toString() ?? '';
    final status = _labelStatus(statusAsli);
    final statusColor = _warnaStatus(statusAsli);

    final foto = item['foto_profil']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Foto siswa.
          _buildFoto(foto, nama),

          const SizedBox(width: 13),

          // Informasi siswa dan pengajuan.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  bakat,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[700],
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Kelas: $kelas',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 8),

                // Badge status.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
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
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 55,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              widget.idSiswa != null
                  ? 'Belum ada pengajuan bakat dari siswa ini'
                  : 'Belum ada pengajuan bakat',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 45,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil data penilaian',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 14),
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

  // ==========================================
  // BUILD HALAMAN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 58,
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

      body: SafeArea(
        child: Column(
          children: [
            // Identitas siswa yang dipilih.
            if (widget.idSiswa != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.person_search_rounded,
                      color: purple,
                      size: 21,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Menampilkan pengajuan siswa yang dipilih',
                        style: TextStyle(
                          color: darkPurple,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Filter status.
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    _tabs.length,
                    (index) => Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: _buildTab(_tabs[index], index),
                    ),
                  ),
                ),
              ),
            ),

            // Daftar penilaian.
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
                    return _buildErrorState(snapshot.error!);
                  }

                  final semuaData = snapshot.data ?? [];
                  final filteredData = _filterData(semuaData);

                  if (semuaData.isEmpty || filteredData.isEmpty) {
                    return _buildEmptyState();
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
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Expanded(
                        child: RefreshIndicator(
                          color: purple,
                          onRefresh: _refreshData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              14,
                              4,
                              14,
                              16,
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
      ),
    );
  }
}