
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
  String _role = '';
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

  // ==========================================
  // MENGAMBIL DATA JADWAL
  // ==========================================

  Future<void> _fetchJadwal() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Akun belum login.');
      }

      String role = '';
      String? idRole;

      // MENGECEK ROLE SISWA
      final siswa = await supabase
          .from('siswa')
          .select('id_siswa')
          .eq('user_id', user.id)
          .maybeSingle();

      if (siswa != null) {
        role = 'siswa';
        idRole = siswa['id_siswa'].toString();
      } else {
        // MENGECEK ROLE GURU
        final guru = await supabase
            .from('guru')
            .select('id_guru')
            .eq('user_id', user.id)
            .maybeSingle();

        if (guru != null) {
          role = 'guru';
          idRole = guru['id_guru'].toString();
        } else {
          // MENGECEK ROLE ADMIN
          final admin = await supabase
              .from('admin')
              .select('id_admin')
              .eq('user_id', user.id)
              .maybeSingle();

          if (admin != null) {
            role = 'admin';
            idRole = admin['id_admin'].toString();
          }
        }
      }

      if (role.isEmpty || idRole == null) {
        throw Exception('Role akun tidak ditemukan.');
      }

      // ==========================================
      // MENGAMBIL JADWAL BERDASARKAN ROLE
      // ==========================================

      List<dynamic> response = [];

      try {
        var query = supabase.from('jadwal_kegiatan').select();

        if (role == 'guru') {
          query = query.eq('id_guru', idRole);
        }

        final res = await query.order('tanggal', ascending: true);
        response = List<dynamic>.from(res);
      } catch (e) {
        debugPrint('Error query jadwal_kegiatan: $e');
      }

      // Jika role adalah siswa dan di jadwal_kegiatan belum ada data khusus,
      // ambil riwayat pengajuan bakat siswa agar halaman tidak kosong
      if (response.isEmpty && role == 'siswa') {
        try {
          final pengajuan = await supabase
              .from('pengajuan_bakat')
              .select(
                'id_pengajuan, status, tanggal_pengajuan, deskripsi, '
                'bakat:id_bakat(id_bakat, nama_bakat, kategori)',
              )
              .eq('id_siswa', idRole)
              .order('tanggal_pengajuan', ascending: false);

          for (final p in pengajuan) {
            final b = p['bakat'] as Map<String, dynamic>? ?? {};
            response.add({
              'id_jadwal': p['id_pengajuan'],
              'nama_kegiatan': 'Pengujian Bakat: ${b['nama_bakat'] ?? 'Bakat'}',
              'tanggal': p['tanggal_pengajuan'],
              'waktu': '08:00 - Selesai',
              'tempat': 'Ruang Uji Bakat',
              'status': p['status'] ?? 'Menunggu',
              'deskripsi_kegiatan': p['deskripsi'] ?? 'Pengajuan pengujian bakat siswa',
              'id_bakat': b['id_bakat'],
              'nama_bakat': b['nama_bakat'] ?? 'Bakat',
              'kategori_bakat': b['kategori'] ?? 'Umum',
              'nama_guru': 'Guru Juri',
            });
          }
        } catch (e) {
          debugPrint('Error fallback pengajuan_bakat: $e');
        }
      }

      final jadwalList =
          List<Map<String, dynamic>>.from(response);

      // ==========================================
      // MENGAMBIL ID GURU DAN ID BAKAT
      // ==========================================

      final guruIds = jadwalList
          .map((item) => item['id_guru']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      final bakatIds = jadwalList
          .map((item) => item['id_bakat']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      Map<String, Map<String, dynamic>> guruMap = {};
      Map<String, Map<String, dynamic>> bakatMap = {};

      // ==========================================
      // MENGAMBIL NAMA GURU
      // ==========================================

      if (guruIds.isNotEmpty) {
        try {
          final guruResponse = await supabase
              .from('guru')
              .select()
              .inFilter('id_guru', guruIds);

          for (final item in guruResponse) {
            final gId = (item['id_guru'] ?? item['id'] ?? '').toString();
            if (gId.isNotEmpty) {
              guruMap[gId] = Map<String, dynamic>.from(item);
            }
          }
        } catch (e) {
          debugPrint('Error ambil data guru: $e');
        }
      }

      // ==========================================
      // MENGAMBIL NAMA BAKAT
      // ==========================================

      if (bakatIds.isNotEmpty) {
        try {
          final bakatResponse = await supabase
              .from('bakat')
              .select('id_bakat, nama_bakat, kategori')
              .inFilter('id_bakat', bakatIds);

          for (final item in bakatResponse) {
            bakatMap[item['id_bakat'].toString()] =
                Map<String, dynamic>.from(item);
          }
        } catch (e) {
          debugPrint('Error ambil data bakat: $e');
        }
      }

      // ==========================================
      // MENGGABUNGKAN DATA JADWAL
      // ==========================================

      final hasil = jadwalList.map((item) {
        final guruId = item['id_guru']?.toString();
        final bakatId = item['id_bakat']?.toString();

        final dataGuru = guruMap[guruId];
        final dataBakat = bakatMap[bakatId];

        return {
          ...item,
          'nama_guru': item['nama_guru'] ?? dataGuru?['nama_guru'] ?? '-',
          'nama_bakat': item['nama_bakat'] ?? dataBakat?['nama_bakat'] ?? '-',
          'kategori_bakat': item['kategori_bakat'] ?? dataBakat?['kategori'] ?? '-',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _role = role;
        _jadwal = hasil;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal mengambil jadwal: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ==========================================
  // FILTER STATUS
  // ==========================================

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
        return [
          'aktif',
          'terdaftar',
          'disetujui',
          'menunggu',
          'pending',
          'proses',
        ].contains(status);
      }

      if (_filterAktif == 'Selesai') {
        return status == 'selesai';
      }

      if (_filterAktif == 'Dibatalkan') {
        return [
          'dibatalkan',
          'ditolak',
        ].contains(status);
      }

      return false;
    }).toList();
  }

  // ==========================================
  // FORMAT TANGGAL
  // ==========================================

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
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    return bulan[date.month - 1];
  }

  // ==========================================
  // WARNA STATUS
  // ==========================================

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

  // ==========================================
  // FILTER CHIP
  // ==========================================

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

  // ==========================================
  // INFORMASI KEGIATAN
  // ==========================================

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

  // ==========================================
  // KARTU KEGIATAN
  // ==========================================

  Widget _kartuJadwal(Map<String, dynamic> item) {
    final nama = item['nama_kegiatan']?.toString() ?? '-';
    final waktu = item['waktu']?.toString() ?? '-';
    final tempat = item['tempat']?.toString() ?? '-';
    final status = item['status']?.toString() ?? '-';
    final guru = item['nama_guru']?.toString() ?? '-';
    final bakat = item['nama_bakat']?.toString() ?? '-';
    final kategori = item['kategori_bakat']?.toString() ?? '-';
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
                    _infoRow(
                      Icons.access_time,
                      waktu,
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

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _emptyState() {
    String pesan;

    if (_filterAktif != 'Semua') {
      pesan = 'Belum ada kegiatan dengan status $_filterAktif.';
    } else if (_role == 'siswa') {
      pesan = 'Data kegiatan akan muncul di sini.';
    } else if (_role == 'guru') {
      pesan = 'Belum ada jadwal kegiatan yang ditugaskan.';
    } else {
      pesan = 'Data kegiatan akan muncul di sini.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 65,
              color: Color(0xFFB9AEFF),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum ada riwayat kegiatan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pesan,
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

  // ==========================================
  // BUILD
  // ==========================================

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
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 15),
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
                      'Riwayat Kegiatan',
                      style: TextStyle(
                        fontSize: 22,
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

            // JUDUL DAN DESKRIPSI
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daftar Riwayat Pengujian',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Pantau kegiatan dan pengujian bakat siswa.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 23),
                  _buildFilter(),
                ],
              ),
            ),

            // ISI HALAMAN
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: purple,
                      ),
                    )
                  : _error.isNotEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 42,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _error,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _fetchJadwal,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: purple,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : daftarJadwal.isEmpty
                          ? RefreshIndicator(
                              color: purple,
                              onRefresh: _fetchJadwal,
                              child: ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(
                                    height: MediaQuery.of(context)
                                            .size
                                            .height *
                                        0.58,
                                    child: _emptyState(),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              color: purple,
                              onRefresh: _fetchJadwal,
                              child: ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  5,
                                  16,
                                  20,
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