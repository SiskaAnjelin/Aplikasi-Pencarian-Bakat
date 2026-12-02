
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailJadwalPage extends StatefulWidget {
  const DetailJadwalPage({super.key});

  @override
  State<DetailJadwalPage> createState() => _DetailJadwalPageState();
}

class _DetailJadwalPageState extends State<DetailJadwalPage> {
  final supabase = Supabase.instance.client;

  static const Color purple = Color(0xFF6C5CFF);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color darkPurple = Color(0xFF29264F);

  bool _isLoading = true;
  String _error = '';
  String _filterAktif = 'Semua';

  List<Map<String, dynamic>> _jadwal = [];

  final List<String> _filters = [
    'Semua',
    'Aktif',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _fetchJadwal();
  }

  // MENGAMBIL DATA JADWAL DARI SUPABASE
  Future<void> _fetchJadwal() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      // Mengambil seluruh data jadwal.
      final response = await supabase
          .from('jadwal_kegiatan')
          .select()
          .order('tanggal', ascending: true);

      final jadwalList =
          List<Map<String, dynamic>>.from(response);

      // Mengumpulkan ID guru yang tidak NULL.
      final guruIds = jadwalList
          .map((item) => item['id_guru']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      // Mengumpulkan ID bakat yang tidak NULL.
      final bakatIds = jadwalList
          .map((item) => item['id_bakat']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      Map<String, String> guruMap = {};
      Map<String, String> bakatMap = {};

      // MENGAMBIL NAMA GURU
      if (guruIds.isNotEmpty) {
        try {
          final guruResponse = await supabase
              .from('guru')
              .select('id_guru, nama_guru')
              .inFilter('id_guru', guruIds);

          for (final guru in guruResponse) {
            final id = guru['id_guru']?.toString();

            if (id != null) {
              guruMap[id] =
                  guru['nama_guru']?.toString() ?? '-';
            }
          }
        } catch (e) {
          debugPrint('Gagal mengambil data guru: $e');
        }
      }

      // MENGAMBIL NAMA BAKAT
      // Hanya mengambil kolom yang dibutuhkan.
      // Tidak mengambil kolom kategori karena belum dipastikan
      // tersedia pada tabel bakat.
      if (bakatIds.isNotEmpty) {
        try {
          final bakatResponse = await supabase
              .from('bakat')
              .select('id_bakat, nama_bakat')
              .inFilter('id_bakat', bakatIds);

          for (final bakat in bakatResponse) {
            final id = bakat['id_bakat']?.toString();

            if (id != null) {
              bakatMap[id] =
                  bakat['nama_bakat']?.toString() ?? '-';
            }
          }
        } catch (e) {
          debugPrint('Gagal mengambil data bakat: $e');
        }
      }

      // MENGGABUNGKAN DATA JADWAL, GURU, DAN BAKAT
      final hasil = jadwalList.map((item) {
        final guruId = item['id_guru']?.toString();
        final bakatId = item['id_bakat']?.toString();

        return {
          ...item,
          'nama_guru': guruId == null
              ? '-'
              : guruMap[guruId] ?? '-',
          'nama_bakat': bakatId == null
              ? '-'
              : bakatMap[bakatId] ?? '-',
          'kategori_bakat': '-',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _jadwal = hasil;
        _isLoading = false;
      });

      debugPrint('Jumlah jadwal berhasil diambil: ${hasil.length}');
    } catch (e) {
      debugPrint('Gagal mengambil jadwal: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  // FILTER JADWAL BERDASARKAN STATUS
  List<Map<String, dynamic>> get _jadwalTerfilter {
    if (_filterAktif == 'Semua') {
      return _jadwal;
    }

    return _jadwal.where((item) {
      final status = (item['status'] ?? '')
          .toString()
          .toLowerCase()
          .trim();

      if (_filterAktif == 'Aktif') {
        return status == 'aktif' ||
            status == 'terdaftar' ||
            status == 'disetujui';
      }

      if (_filterAktif == 'Selesai') {
        return status == 'selesai';
      }

      if (_filterAktif == 'Dibatalkan') {
        return status == 'dibatalkan' ||
            status == 'ditolak';
      }

      return false;
    }).toList();
  }

  // FORMAT TANGGAL
  DateTime? _parseTanggal(dynamic tanggal) {
    if (tanggal == null) return null;
    return DateTime.tryParse(tanggal.toString());
  }

  String _formatTanggal(dynamic tanggal) {
    final date = _parseTanggal(tanggal);

    if (date == null) return '-';

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }

  String _formatHari(dynamic tanggal) {
    return _parseTanggal(tanggal)?.day.toString() ?? '-';
  }

  String _formatBulan(dynamic tanggal) {
    final date = _parseTanggal(tanggal);

    if (date == null) return '-';

    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return bulan[date.month - 1];
  }

  // WARNA STATUS
  Color _warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'aktif':
      case 'terdaftar':
      case 'disetujui':
        return const Color(0xFFD1F2D9);

      case 'selesai':
        return const Color(0xFFD3E3FD);

      case 'dibatalkan':
      case 'ditolak':
        return const Color(0xFFFFDADA);

      default:
        return const Color(0xFFFFF0CC);
    }
  }

  Color _warnaTeksStatus(String status) {
    switch (status.toLowerCase()) {
      case 'aktif':
      case 'terdaftar':
      case 'disetujui':
        return const Color(0xFF1E7E34);

      case 'selesai':
        return const Color(0xFF2456A6);

      case 'dibatalkan':
      case 'ditolak':
        return Colors.red;

      default:
        return const Color(0xFF946200);
    }
  }

  // FILTER CHIP
  Widget _buildFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = _filterAktif == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _filterAktif = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: selected ? purple : lightPurple,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : darkPurple,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // BARIS INFORMASI
  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey.shade500,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BARIS DETAIL
  Widget _detailRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: purple, size: 17),
          const SizedBox(width: 9),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 12)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: darkPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // KARTU JADWAL
  Widget _kartuJadwal(Map<String, dynamic> item) {
    final nama = item['nama_kegiatan']?.toString() ?? '-';
    final waktu = item['waktu']?.toString() ?? '-';
    final tempat = item['tempat']?.toString() ?? '-';
    final status = item['status']?.toString() ?? '-';
    final guru = item['nama_guru']?.toString() ?? '-';
    final bakat = item['nama_bakat']?.toString() ?? '-';
    final kategori =
        item['kategori_bakat']?.toString() ?? '-';
    final deskripsi =
        item['deskripsi_kegiatan']?.toString() ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 62,
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatHari(item['tanggal']),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                    Text(
                      _formatBulan(item['tanggal']),
                      style: const TextStyle(
                        fontSize: 11,
                        color: darkPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _infoRow(
                      Icons.calendar_today_outlined,
                      _formatTanggal(item['tanggal']),
                    ),
                    _infoRow(Icons.access_time, waktu),
                    _infoRow(
                      Icons.location_on_outlined,
                      tempat,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),
          _detailRow(
            Icons.category_outlined,
            'Nama Bakat',
            bakat,
          ),
          _detailRow(
            Icons.interests_outlined,
            'Kategori',
            kategori,
          ),
          _detailRow(
            Icons.person_outline,
            'Guru Juri',
            guru,
          ),
          const SizedBox(height: 5),
          const Text(
            'Deskripsi Kegiatan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              deskripsi.isEmpty ? '-' : deskripsi,
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Text(
                'Status',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _warnaStatus(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _warnaTeksStatus(status),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TAMPILAN KETIKA DATA KOSONG
  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 65,
              color: Color(0xFFB9AEFF),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum ada jadwal penampilan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _filterAktif == 'Semua'
                  ? 'Data jadwal akan muncul di sini.'
                  : 'Belum ada jadwal dengan status $_filterAktif.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN KETIKA ERROR
  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Jadwal',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _fetchJadwal,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BUILD HALAMAN
  @override
  Widget build(BuildContext context) {
    final daftarJadwal = _jadwalTerfilter;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                12,
                18,
                15,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: darkPurple,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Kelola Jadwal Penampilan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _fetchJadwal,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: purple,
                      size: 27,
                    ),
                  ),
                ],
              ),
            ),

            // JUDUL DAN JUMLAH JADWAL
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                5,
                20,
                15,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Jadwal Penampilan',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                  ),
                  Text(
                    '${_jadwal.length} Jadwal',
                    style: const TextStyle(
                      fontSize: 12,
                      color: purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // FILTER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: _buildFilter(),
            ),

            const SizedBox(height: 15),

            // ISI HALAMAN
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: purple,
                      ),
                    )
                  : _error.isNotEmpty
                      ? _errorState()
                      : daftarJadwal.isEmpty
                          ? _emptyState()
                          : RefreshIndicator(
                              color: purple,
                              onRefresh: _fetchJadwal,
                              child: ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(
                                  20,
                                  5,
                                  20,
                                  25,
                                ),
                                itemCount: daftarJadwal.length,
                                itemBuilder: (context, index) {
                                  return _kartuJadwal(
                                    daftarJadwal[index],
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
