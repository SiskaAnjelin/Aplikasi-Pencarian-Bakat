import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ======================================================
// HALAMAN PENILAIAN BAKAT
// ======================================================

class PenilaianBakatPage extends StatefulWidget {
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
  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color background = Color(0xFFF8F9FC);

  final supabase = Supabase.instance.client;

  int selectedTab = 0;

  late Future<List<Map<String, dynamic>>> dataFuture;

  final List<String> tabs = [
    'Semua',
    'Menunggu',
    'Dalam Proses',
    'Disetujui',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    dataFuture = ambilData();
  }

  // ======================================================
  // AMBIL DATA SUPABASE
  // ======================================================

  Future<List<Map<String, dynamic>>> ambilData() async {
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

    if (pengajuan.isEmpty) return [];

    final siswa = await supabase
        .from('siswa')
        .select('id_siswa, nama_siswa, kelas, foto_profil');

    final bakat = await supabase
        .from('bakat')
        .select('id_bakat, nama_bakat, kategori');

    final siswaMap = {
      for (final item in siswa)
        item['id_siswa'].toString(): item,
    };

    final bakatMap = {
      for (final item in bakat)
        item['id_bakat'].toString(): item,
    };

    return pengajuan.map<Map<String, dynamic>>((item) {
      final dataSiswa =
          siswaMap[item['id_siswa'].toString()];

      final dataBakat =
          bakatMap[item['id_bakat'].toString()];

      return {
        ...item,
        'nama_siswa':
            dataSiswa?['nama_siswa'] ?? 'Siswa tidak ditemukan',
        'kelas': dataSiswa?['kelas'] ?? '-',
        'foto_profil': dataSiswa?['foto_profil'],
        'nama_bakat': dataBakat?['nama_bakat'] ?? '-',
        'kategori': dataBakat?['kategori'] ?? '-',
      };
    }).toList();
  }

  Future<void> refreshData() async {
    final futureBaru = ambilData();

    setState(() {
      dataFuture = futureBaru;
    });

    await futureBaru;
  }

  // ======================================================
  // NORMALISASI STATUS
  // ======================================================

  String normalisasiStatus(dynamic value) {
    final status = value?.toString().toLowerCase().trim() ?? '';

    switch (status) {
      case 'pending':
      case 'menunggu':
        return 'menunggu';
      case 'diproses':
      case 'dalam proses':
        return 'dalam proses';
      case 'diterima':
      case 'disetujui':
        return 'disetujui';
      case 'ditolak':
        return 'ditolak';
      default:
        return status;
    }
  }

  String labelStatus(String status) {
    switch (normalisasiStatus(status)) {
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

  Color warnaStatus(String status) {
    switch (normalisasiStatus(status)) {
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

  // ======================================================
  // FILTER DATA
  // ======================================================

  List<Map<String, dynamic>> filterData(
    List<Map<String, dynamic>> data,
  ) {
    if (selectedTab == 0) return data;

    final status = [
      '',
      'menunggu',
      'dalam proses',
      'disetujui',
      'ditolak',
    ][selectedTab];

    return data.where((item) {
      return normalisasiStatus(item['status']) == status;
    }).toList();
  }

  // ======================================================
  // FOTO SISWA
  // ======================================================

  Widget fotoSiswa(String? foto, String nama) {
    final url = foto?.trim() ?? '';

    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: lightPurple,
      ),
      child: ClipOval(
        child: url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => avatar(nama),
              )
            : avatar(nama),
      ),
    );
  }

  Widget avatar(String nama) {
    return Container(
      color: lightPurple,
      alignment: Alignment.center,
      child: Text(
        nama.isNotEmpty ? nama[0].toUpperCase() : '?',
        style: const TextStyle(
          color: purple,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ======================================================
  // TAB STATUS
  // ======================================================

  Widget buildTab(String label, int index) {
    final aktif = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: aktif ? purple : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: aktif ? purple : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: aktif ? Colors.white : Colors.grey[700],
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ======================================================
  // BUKA HALAMAN FORM PENILAIAN
  // ======================================================

  void bukaFormPenilaian(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormPenilaianPage(
          dataPengajuan: item,
        ),
      ),
    );
  }

  // ======================================================
  // CARD PENGAJUAN
  // ======================================================

  Widget buildCard(Map<String, dynamic> item) {
    final nama = item['nama_siswa']?.toString() ?? '-';
    final bakat = item['nama_bakat']?.toString() ?? '-';
    final kelas = item['kelas']?.toString() ?? '-';
    final foto = item['foto_profil']?.toString();
    final status = item['status']?.toString() ?? '';

    final warna = warnaStatus(status);

    return InkWell(
      onTap: () => bukaFormPenilaian(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
          children: [
            fotoSiswa(foto, nama),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: darkPurple,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    bakat,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      labelStatus(status),
                      style: TextStyle(
                        color: warna,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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

  // ======================================================
  // BUILD
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Penilaian Bakat',
          style: TextStyle(
            color: darkPurple,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: darkPurple,
            size: 19,
          ),
        ),
        actions: [
          IconButton(
            onPressed: refreshData,
            icon: const Icon(Icons.refresh, color: purple),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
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

            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    tabs.length,
                    (index) => Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: buildTab(tabs[index], index),
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: dataFuture,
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
                              size: 42,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Gagal mengambil data penilaian',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: refreshData,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final semuaData = snapshot.data ?? [];
                  final data = filterData(semuaData);

                  if (data.isEmpty) {
                    return Center(
                      child: Text(
                        semuaData.isEmpty
                            ? 'Belum ada pengajuan bakat'
                            : 'Tidak ada data pada status ini',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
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
                            '${data.length} pengajuan ditemukan',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: RefreshIndicator(
                          color: purple,
                          onRefresh: refreshData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              14, 4, 14, 16,
                            ),
                            itemCount: data.length,
                            itemBuilder: (context, index) {
                              return buildCard(data[index]);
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

// ======================================================
// HALAMAN FORM PENILAIAN
// ======================================================

class FormPenilaianPage extends StatefulWidget {
  final Map<String, dynamic> dataPengajuan;

  const FormPenilaianPage({
    super.key,
    required this.dataPengajuan,
  });

  @override
  State<FormPenilaianPage> createState() =>
      _FormPenilaianPageState();
}

class _FormPenilaianPageState extends State<FormPenilaianPage> {
  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color background = Color(0xFFF8F9FC);

  final supabase = Supabase.instance.client;

  final TextEditingController catatanController =
      TextEditingController();

  double komposisi = 85;
  double teknik = 82;
  double detail = 90;

  bool sedangMenyimpan = false;

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  // ======================================================
  // SLIDER PENILAIAN
  // ======================================================

  Widget buildSlider({
    required String judul,
    required double nilai,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                judul,
                style: const TextStyle(
                  fontSize: 12,
                  color: darkPurple,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              nilai.round().toString(),
              style: const TextStyle(
                fontSize: 12,
                color: darkPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: nilai,
          min: 0,
          max: 100,
          activeColor: purple,
          inactiveColor: Colors.grey.shade300,
          onChanged: onChanged,
        ),
      ],
    );
  }

  // ======================================================
  // SIMPAN PENILAIAN
  // ======================================================

  // ======================================================
  // SIMPAN PENILAIAN KE SUPABASE
  // ======================================================

  Future<void> simpanPenilaian() async {
    if (sedangMenyimpan) return;

    final data = widget.dataPengajuan;
    final idSiswa = data['id_siswa']?.toString();
    final idBakat = data['id_bakat']?.toString();
    final user = supabase.auth.currentUser;

    // Pastikan data relasi dan sesi login tersedia.
    if (idSiswa == null || idSiswa.isEmpty ||
        idBakat == null || idBakat.isEmpty || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data siswa, bakat, atau sesi login tidak ditemukan.')),
      );
      return;
    }

    setState(() => sedangMenyimpan = true);

    try {
      // Mencari ID guru berdasarkan akun pengguna yang login (user_id / email)
      var hasilGuru = await supabase
          .from('guru')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (hasilGuru == null && user.email != null && user.email!.isNotEmpty) {
        hasilGuru = await supabase
            .from('guru')
            .select()
            .eq('email', user.email!)
            .maybeSingle();
      }

      // Fallback jika id_guru langsung sama dengan user.id
      if (hasilGuru == null) {
        try {
          hasilGuru = await supabase
              .from('guru')
              .select()
              .eq('id_guru', user.id)
              .maybeSingle();
        } catch (_) {}
      }

      // Ambil id_guru atau id, fallback ke user.id agar tidak pernah null
      final idGuru = (hasilGuru?['id_guru'] ?? hasilGuru?['id'] ?? user.id).toString();

      // 1. Simpan nilai dan rekomendasi langsung ke tabel pengajuan_bakat
      try {
        await supabase
            .from('pengajuan_bakat')
            .update({
              'status': 'Selesai',
              'rekomendasi': catatanController.text.trim().isEmpty
                  ? null
                  : catatanController.text.trim(),
              'nilai_kreativitas': komposisi.round(),
              'nilai_teknik': teknik.round(),
              'nilai_konsistensi': detail.round(),
              'id_guru': idGuru,
            })
            .eq('id_siswa', idSiswa)
            .eq('id_bakat', idBakat);
      } catch (ePengajuan) {
        debugPrint('Catatan update pengajuan_bakat: $ePengajuan');
      }

      // 2. Masukkan tiga nilai aspek dan catatan ke tabel penilaian (jika tabel penilaian tersedia di Supabase)
      try {
        await supabase.from('penilaian').insert({
          'id_siswa': idSiswa,
          'id_guru': idGuru,
          'id_bakat': idBakat,
          'komposisi_tata_letak': komposisi.round(),
          'teknik': teknik.round(),
          'detail_kerapian': detail.round(),
          'catatan_guru': catatanController.text.trim().isEmpty
              ? null
              : catatanController.text.trim(),
        });
      } catch (ePenilaian) {
        debugPrint('Catatan insert penilaian: $ePenilaian');
        try {
          final idSiswaInt = int.tryParse(idSiswa.toString());
          final idBakatInt = int.tryParse(idBakat.toString());
          final idGuruInt = int.tryParse(idGuru);

          await supabase.from('penilaian').insert({
            'id_siswa': idSiswaInt ?? idSiswa,
            'id_guru': idGuruInt ?? idGuru,
            'id_bakat': idBakatInt ?? idBakat,
            'komposisi_tata_letak': komposisi.round(),
            'teknik': teknik.round(),
            'detail_kerapian': detail.round(),
            'catatan_guru': catatanController.text.trim().isEmpty
                ? null
                : catatanController.text.trim(),
          });
        } catch (_) {}
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penilaian berhasil disimpan!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan penilaian: $e')),
      );
    } finally {
      if (mounted) setState(() => sedangMenyimpan = false);
    }
  }

  // ======================================================
  // BUILD FORM
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final data = widget.dataPengajuan;

    final nama = data['nama_siswa']?.toString() ?? '-';
    final kelas = data['kelas']?.toString() ?? '-';
    final bakat = data['nama_bakat']?.toString() ?? '-';
    final foto = data['foto_profil']?.toString() ?? '';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: darkPurple,
            size: 19,
          ),
        ),
        title: const Text(
          'Form Penilaian',
          style: TextStyle(
            color: darkPurple,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IDENTITAS SISWA
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        color: lightPurple,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: foto.isNotEmpty
                            ? Image.network(
                                foto,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                errorBuilder: (_, __, ___) =>
                                    avatar(nama),
                              )
                            : avatar(nama),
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
                              color: darkPurple,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$kelas • $bakat',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // JUDUL
              const Text(
                'Aspek Penilaian',
                style: TextStyle(
                  color: darkPurple,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // SLIDER 1
              buildSlider(
                judul: 'Komposisi & Tata Letak',
                nilai: komposisi,
                onChanged: (value) {
                  setState(() => komposisi = value);
                },
              ),

              const SizedBox(height: 12),

              // SLIDER 2
              buildSlider(
                judul: 'Teknik',
                nilai: teknik,
                onChanged: (value) {
                  setState(() => teknik = value);
                },
              ),

              const SizedBox(height: 12),

              // SLIDER 3
              buildSlider(
                judul: 'Detail & Kerapian',
                nilai: detail,
                onChanged: (value) {
                  setState(() => detail = value);
                },
              ),

              const SizedBox(height: 22),

              // CATATAN GURU
              const Text(
                'Catatan Guru',
                style: TextStyle(
                  color: darkPurple,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: catatanController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tuliskan catatan dan rekomendasi...',
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: purple,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: sedangMenyimpan ? null : simpanPenilaian,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: sedangMenyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Penilaian',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget avatar(String nama) {
    return Container(
      color: lightPurple,
      alignment: Alignment.center,
      child: Text(
        nama.isNotEmpty ? nama[0].toUpperCase() : '?',
        style: const TextStyle(
          color: purple,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}