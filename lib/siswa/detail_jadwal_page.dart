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
  static const Color darkPurple = Color(0xFF29264F);

  bool isLoading = false;

  // Data jadwal (default jika di database belum ada data)
  Map<String, dynamic> jadwal = {
    'nama_kegiatan': 'Tari Tradisional',
    'tanggal': '2026-09-12',
    'waktu': '08.00 - 08.30',
    'tempat': 'Ruang 200',
    'kelas': 'XII RPL D',
    'deskripsi_kegiatan':
        'Peserta dinilai melalui praktik tari perorangan, meliputi ketepatan gerak, penguasaan koreografi, dan ekspresi sesuai standar lomba.',
    'status': 'Terdaftar',
  };

  // Data guru juri (default)
  Map<String, dynamic> guru = {
    'nama_guru': 'Bu Reza',
    'bidang': 'Guru Seni',
    'foto_profil': null,
  };

  @override
  void initState() {
    super.initState();
    _ambilDetailJadwal();
  }

  // =========================================
  // AMBIL DETAIL JADWAL DARI SUPABASE
  // =========================================

  Future<void> _ambilDetailJadwal() async {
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

      // Ambil jadwal dari Supabase
      Map<String, dynamic>? dataJadwal;

      if (targetIdJadwal != null) {
        final res = await supabase
            .from('jadwal_kegiatan')
            .select()
            .eq('id_jadwal', targetIdJadwal)
            .maybeSingle();
        if (res != null) {
          dataJadwal = Map<String, dynamic>.from(res);
        }
      } else {
        final res = await supabase
            .from('jadwal_kegiatan')
            .select()
            .order('tanggal', ascending: true)
            .limit(1)
            .maybeSingle();
        if (res != null) {
          dataJadwal = Map<String, dynamic>.from(res);
        }
      }

      // Jika data jadwal ditemukan di database, update state
      if (dataJadwal != null && mounted) {
        setState(() {
          jadwal['nama_kegiatan'] =
              dataJadwal?['nama_kegiatan'] ?? jadwal['nama_kegiatan'];
          jadwal['tanggal'] =
              dataJadwal?['tanggal'] ?? jadwal['tanggal'];
          jadwal['waktu'] =
              dataJadwal?['waktu'] ?? jadwal['waktu'];
          jadwal['tempat'] =
              dataJadwal?['tempat'] ?? jadwal['tempat'];
          jadwal['kelas'] =
              dataJadwal?['kelas'] ?? jadwal['kelas'];
          jadwal['deskripsi_kegiatan'] =
              dataJadwal?['deskripsi_kegiatan'] ?? jadwal['deskripsi_kegiatan'];
          jadwal['status'] =
              dataJadwal?['status'] ?? jadwal['status'];
        });

        // Ambil data guru juri jika ada id_guru
        final idGuru = dataJadwal['id_guru'];
        if (idGuru != null) {
          final resGuru = await supabase
              .from('guru')
              .select()
              .eq('id_guru', idGuru)
              .maybeSingle();

          if (resGuru != null && mounted) {
            setState(() {
              guru = Map<String, dynamic>.from(resGuru);
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error mengambil detail jadwal (menggunakan data default): $e');
    }
  }

  // =========================================
  // HELPER FORMAT TANGGAL
  // =========================================

  DateTime? _parseTanggal(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  String _hari(dynamic value) {
    final tgl = _parseTanggal(value);
    return tgl != null ? tgl.day.toString() : '12';
  }

  String _bulan(dynamic value) {
    final tgl = _parseTanggal(value);
    if (tgl == null) return 'Sep';

    const daftarBulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return daftarBulan[tgl.month - 1];
  }

  String _tahun(dynamic value) {
    final tgl = _parseTanggal(value);
    return tgl != null ? tgl.year.toString() : '2026';
  }

  // =========================================
  // HELPER WARNA STATUS
  // =========================================

  Color _warnaBackgroundStatus(String status) {
    switch (status.toLowerCase().trim()) {
      case 'terdaftar':
      case 'aktif':
      case 'disetujui':
        return const Color(0xFFD1F2D9);
      case 'selesai':
        return const Color(0xFFD3E3FD);
      case 'dibatalkan':
      case 'ditolak':
        return const Color(0xFFFFDADA);
      default:
        return const Color(0xFFFFF0D5);
    }
  }

  Color _warnaTeksStatus(String status) {
    switch (status.toLowerCase().trim()) {
      case 'terdaftar':
      case 'aktif':
      case 'disetujui':
        return const Color(0xFF1E7E34);
      case 'selesai':
        return const Color(0xFF2456A6);
      case 'dibatalkan':
      case 'ditolak':
        return Colors.red.shade700;
      default:
        return const Color(0xFFB77900);
    }
  }

  // =========================================
  // KARTU JADWAL (CARD ATAS)
  // =========================================

  Widget _kartuJadwal() {
    final namaKegiatan = jadwal['nama_kegiatan']?.toString() ?? 'Tari Tradisional';
    final tanggal = jadwal['tanggal'];
    final waktu = jadwal['waktu']?.toString() ?? '08.00 - 08.30';
    final tempat = jadwal['tempat']?.toString() ?? 'Ruang 200';
    final kelas = jadwal['kelas']?.toString() ?? 'XII RPL D';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          // Kotak Ungu Tanggal
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: const Color(0xFFD3CFF8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _hari(tanggal),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),
                Text(
                  _bulan(tanggal),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                    height: 1.1,
                  ),
                ),
                Text(
                  _tahun(tanggal),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Detail Teks Jadwal
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaKegiatan,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      waktu,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.door_sliding_outlined,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tempat,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      kelas,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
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
    final nama = guru['nama_guru']?.toString() ?? 'Bu Reza';
    final bidang = (guru['bidang'] ??
            guru['keahlian'] ??
            guru['deskripsi'] ??
            'Guru Seni')
        .toString();
    final fotoUrl = guru['foto_profil']?.toString();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFD3E3FD),
            backgroundImage: (fotoUrl != null && fotoUrl.isNotEmpty)
                ? NetworkImage(fotoUrl)
                : null,
            child: (fotoUrl == null || fotoUrl.isEmpty)
                ? const Icon(
                    Icons.person,
                    color: Colors.grey,
                    size: 24,
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nama,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                bidang,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================
  // KARTU DESKRIPSI KEGIATAN
  // =========================================

  Widget _kartuDeskripsi() {
    final deskripsi = jadwal['deskripsi_kegiatan']?.toString() ??
        'Peserta dinilai melalui praktik tari perorangan, meliputi ketepatan gerak, penguasaan koreografi, dan ekspresi sesuai standar lomba.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.2,
        ),
      ),
      child: Text(
        deskripsi,
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: Colors.black87,
        ),
      ),
    );
  }

  // =========================================
  // KARTU STATUS
  // =========================================

  Widget _kartuStatus() {
    final status = jadwal['status']?.toString() ?? 'Terdaftar';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: _warnaBackgroundStatus(status),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: _warnaTeksStatus(status),
        ),
      ),
    );
  }

  // =========================================
  // BUILD UTAMA
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Back + Judul
              Row(
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Detail Jadwal',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Kartu Jadwal Utama
              _kartuJadwal(),

              const SizedBox(height: 24),

              // Bagian Guru Juri
              const Text(
                'Guru Juri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              _kartuGuru(),

              const SizedBox(height: 24),

              // Bagian Deskripsi Kegiatan
              const Text(
                'Deskripsi Kegiatan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              _kartuDeskripsi(),

              const SizedBox(height: 24),

              // Bagian Status
              const Text(
                'Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              _kartuStatus(),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),

      // Bottom Navigation Bar Siswa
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
