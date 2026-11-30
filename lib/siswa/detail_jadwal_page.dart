
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailJadwalPage extends StatefulWidget {
  final dynamic idJadwal;

  const DetailJadwalPage({
    super.key,
    this.idJadwal,
  });

  @override
  State<DetailJadwalPage> createState() => _DetailJadwalPageState();
}

class _DetailJadwalPageState extends State<DetailJadwalPage> {
  final supabase = Supabase.instance.client;

  static const Color purple = Color(0xFF6C5CFF);
  static const Color lightPurple = Color(0xFFDCD8FF);
  static const Color borderColor = Color(0xFF8580A9);
  static const Color darkPurple = Color(0xFF29264F);

  bool isLoading = true;
  String errorMessage = '';

  Map<String, dynamic>? jadwal;
  Map<String, dynamic>? guru;

  @override
  void initState() {
    super.initState();
    _ambilDetailJadwal();
  }

  // =========================================
  // AMBIL DETAIL JADWAL DARI SUPABASE
  // =========================================

  Future<void> _ambilDetailJadwal() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      dynamic targetIdJadwal = widget.idJadwal;

      if (targetIdJadwal == null) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is Map) {
          targetIdJadwal = args['idJadwal'] ?? args['id_jadwal'];
        } else if (args != null) {
          targetIdJadwal = args;
        }
      }

      final response = targetIdJadwal != null
          ? await supabase
              .from('jadwal_kegiatan')
              .select()
              .eq('id_jadwal', targetIdJadwal)
              .maybeSingle()
          : await supabase
              .from('jadwal_kegiatan')
              .select()
              .order('tanggal', ascending: true)
              .limit(1)
              .maybeSingle();

      if (response == null) {
        throw Exception('Data jadwal tidak ditemukan.');
      }

      final dataJadwal = Map<String, dynamic>.from(response);

      Map<String, dynamic>? dataGuru;

      final idGuru = dataJadwal['id_guru'];

      if (idGuru != null) {
        final responseGuru = await supabase
            .from('guru')
            .select()
            .eq('id_guru', idGuru)
            .maybeSingle();

        if (responseGuru != null) {
          dataGuru = Map<String, dynamic>.from(responseGuru);
        }
      }

      if (!mounted) return;

      setState(() {
        jadwal = dataJadwal;
        guru = dataGuru;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error mengambil detail jadwal: $e');

      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // =========================================
  // FORMAT TANGGAL
  // =========================================

  DateTime? _parseTanggal(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  String _hari(dynamic value) {
    final tanggal = _parseTanggal(value);
    return tanggal?.day.toString() ?? '-';
  }

  String _bulan(dynamic value) {
    final tanggal = _parseTanggal(value);

    if (tanggal == null) return '-';

    const daftarBulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return daftarBulan[tanggal.month - 1];
  }

  String _tahun(dynamic value) {
    final tanggal = _parseTanggal(value);
    return tanggal?.year.toString() ?? '-';
  }

  String _tanggalLengkap(dynamic value) {
    final tanggal = _parseTanggal(value);

    if (tanggal == null) return '-';

    const daftarBulan = [
      'Januari', 'Februari', 'Maret', 'April',
      'Mei', 'Juni', 'Juli', 'Agustus',
      'September', 'Oktober', 'November', 'Desember',
    ];

    return '${tanggal.day} ${daftarBulan[tanggal.month - 1]} ${tanggal.year}';
  }

  // =========================================
  // DATA GURU
  // =========================================

  String get namaGuru {
    return (guru?['nama_guru'] ?? '-').toString();
  }

  String get informasiGuru {
    return (
      guru?['bidang'] ??
      guru?['keahlian'] ??
      guru?['mata_pelajaran'] ??
      'Guru Juri'
    ).toString();
  }

  // =========================================
  // WARNA STATUS
  // =========================================

  Color _warnaStatus(String status) {
    switch (status.toLowerCase().trim()) {
      case 'terdaftar':
      case 'aktif':
      case 'disetujui':
        return const Color(0xFF8DDEA5);

      case 'selesai':
        return const Color(0xFFD3E3FD);

      case 'dibatalkan':
      case 'ditolak':
        return const Color(0xFFFFDADA);

      default:
        return const Color(0xFFFFE7A8);
    }
  }

  Color _warnaTeksStatus(String status) {
    switch (status.toLowerCase().trim()) {
      case 'terdaftar':
      case 'aktif':
      case 'disetujui':
        return const Color(0xFF276B3B);

      case 'selesai':
        return const Color(0xFF2456A6);

      case 'dibatalkan':
      case 'ditolak':
        return Colors.red.shade700;

      default:
        return const Color(0xFF946200);
    }
  }

  // =========================================
  // INFO JADWAL
  // =========================================

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            icon,
            size: 13,
            color: Colors.grey.shade600,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // KARTU JADWAL
  // =========================================

  Widget _kartuJadwal() {
    final namaKegiatan =
        jadwal?['nama_kegiatan']?.toString() ?? '-';

    final tanggal = jadwal?['tanggal'];

    final waktu =
        jadwal?['waktu']?.toString() ?? '-';

    final tempat =
        jadwal?['tempat']?.toString() ?? '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: borderColor,
          width: 0.9,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _hari(tanggal),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),
                Text(
                  _bulan(tanggal),
                  style: const TextStyle(
                    fontSize: 10,
                    color: darkPurple,
                  ),
                ),
                Text(
                  _tahun(tanggal),
                  style: const TextStyle(
                    fontSize: 9,
                    color: darkPurple,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  namaKegiatan,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 7),

                _infoRow(Icons.access_time, waktu),

                _infoRow(
                  Icons.calendar_today_outlined,
                  _tanggalLengkap(tanggal),
                ),

                _infoRow(
                  Icons.location_on_outlined,
                  tempat,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // KARTU GURU JURI
  // =========================================

  Widget _kartuGuru() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: borderColor,
          width: 0.9,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 16,
            backgroundColor: lightPurple,
            child: Icon(
              Icons.person,
              color: purple,
              size: 21,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaGuru,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  informasiGuru,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // DESKRIPSI KEGIATAN
  // =========================================

  Widget _kartuDeskripsi() {
    final deskripsi =
        jadwal?['deskripsi_kegiatan']?.toString() ?? '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: borderColor,
          width: 0.9,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deskripsi Kegiatan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            deskripsi.isEmpty ? '-' : deskripsi,
            style: const TextStyle(
              fontSize: 10,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // STATUS KEGIATAN
  // =========================================

  Widget _kartuStatus() {
    final status =
        jadwal?['status']?.toString() ?? '-';

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: _warnaStatus(status),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: _warnaTeksStatus(status),
          ),
        ),
      ),
    );
  }

  // =========================================
  // ISI DETAIL JADWAL
  // =========================================

  Widget _buildDetail() {
    return RefreshIndicator(
      color: purple,
      onRefresh: _ambilDetailJadwal,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          15, 25, 15, 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _kartuJadwal(),

            const SizedBox(height: 10),

            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Text(
                'Guru Juri',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 9),

            _kartuGuru(),

            const SizedBox(height: 25),

            _kartuDeskripsi(),

            const SizedBox(height: 11),

            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Text(
                'Status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 11),

            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _kartuStatus(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================
  // BUILD
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                15, 12, 15, 8,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 21,
                    ),
                  ),

                  const SizedBox(width: 1),

                  const Text(
                    'Detail Jadwal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: purple,
                      ),
                    )
                  : errorMessage.isNotEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 45,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  errorMessage,
                                  textAlign: TextAlign.center,
                                ),

                                const SizedBox(height: 12),

                                ElevatedButton(
                                  onPressed: _ambilDetailJadwal,
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : jadwal == null
                          ? const Center(
                              child: Text(
                                'Data jadwal tidak ditemukan',
                              ),
                            )
                          : _buildDetail(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: purple,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/dashboard_siswa');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/daftar_bakat');
          } else if (index == 2) {
            // Sedang di halaman Riwayat Jadwal
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/profil_siswa');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            activeIcon: Icon(Icons.search),
            label: 'Cari Bakat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            activeIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
