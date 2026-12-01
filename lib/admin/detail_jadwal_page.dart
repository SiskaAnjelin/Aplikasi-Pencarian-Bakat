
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
  static const Color darkPurple = Color(0xFF29264F);

  bool loading = true;
  String error = '';
  Map<String, dynamic>? data;
  bool sudahMemuat = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (sudahMemuat) return;
    sudahMemuat = true;

    final args = ModalRoute.of(context)?.settings.arguments;

    dynamic idJadwal;

    if (args is Map) {
      idJadwal = args['idJadwal'] ?? args['id_jadwal'];
    } else {
      idJadwal = args;
    }

    if (idJadwal == null) {
      setState(() {
        loading = false;
        error = 'ID jadwal tidak ditemukan.';
      });
      return;
    }

    ambilDetail(idJadwal);
  }

  Future<void> ambilDetail(dynamic idJadwal) async {
    try {
      final response = await supabase
          .from('jadwal_kegiatan')
          .select()
          .eq('id_jadwal', idJadwal)
          .maybeSingle();

      if (response == null) {
        throw Exception('Data jadwal tidak ditemukan.');
      }

      final hasil = Map<String, dynamic>.from(response);

      final idGuru = hasil['id_guru'];
      final idBakat = hasil['id_bakat'];

      if (idGuru != null) {
        final guruResponse = await supabase
            .from('guru')
            .select('nama_guru')
            .eq('id_guru', idGuru)
            .maybeSingle();

        hasil['nama_guru'] =
            guruResponse?['nama_guru']?.toString() ?? '-';
      } else {
        hasil['nama_guru'] = '-';
      }

      if (idBakat != null) {
        final bakatResponse = await supabase
            .from('bakat')
            .select('nama_bakat')
            .eq('id_bakat', idBakat)
            .maybeSingle();

        hasil['nama_bakat'] =
            bakatResponse?['nama_bakat']?.toString() ?? '-';
      } else {
        hasil['nama_bakat'] = '-';
      }

      if (!mounted) return;

      setState(() {
        data = hasil;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        loading = false;
      });
    }
  }

  String formatTanggal(dynamic value) {
    final tanggal = DateTime.tryParse(value?.toString() ?? '');

    if (tanggal == null) return '-';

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

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  String nilai(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '-';
    }

    return value.toString();
  }

  Widget info(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: purple, size: 19),
          const SizedBox(width: 12),
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              nilai(value),
              style: const TextStyle(
                color: darkPurple,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget kartu({
    required String judul,
    required Widget isi,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 16),
          isi,
        ],
      ),
    );
  }

  Color warnaStatus(String status) {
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
        return const Color(0xFFFFF0D5);
    }
  }

  Color warnaTeksStatus(String status) {
    switch (status.toLowerCase()) {
      case 'aktif':
      case 'terdaftar':
      case 'disetujui':
        return const Color(0xFF1E7E34);
      case 'selesai':
        return const Color(0xFF2456A6);
      case 'dibatalkan':
      case 'ditolak':
        return Colors.red.shade700;
      default:
        return Colors.brown;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text('Detail Jadwal'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : error.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 44,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          error,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Kembali'),
                        ),
                      ],
                    ),
                  ),
                )
              : data == null
                  ? const Center(
                      child: Text('Data jadwal tidak tersedia.'),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        kartu(
                          judul: 'Informasi Jadwal',
                          isi: Column(
                            children: [
                              info(
                                Icons.event_outlined,
                                'Nama Kegiatan',
                                data!['nama_kegiatan'],
                              ),
                              info(
                                Icons.calendar_month_outlined,
                                'Tanggal',
                                formatTanggal(data!['tanggal']),
                              ),
                              info(
                                Icons.access_time,
                                'Waktu',
                                data!['waktu'],
                              ),
                              info(
                                Icons.location_on_outlined,
                                'Tempat',
                                data!['tempat'],
                              ),
                              info(
                                Icons.category_outlined,
                                'Bidang Bakat',
                                data!['nama_bakat'],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),

                        kartu(
                          judul: 'Guru Juri',
                          isi: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFEDEBFF),
                                child: Icon(
                                  Icons.person,
                                  color: purple,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nilai(data!['nama_guru']),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: darkPurple,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),

                        kartu(
                          judul: 'Deskripsi Kegiatan',
                          isi: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nilai(data!['deskripsi_kegiatan']),
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Status',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: darkPurple,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: warnaStatus(
                                    nilai(data!['status']),
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  nilai(data!['status']),
                                  style: TextStyle(
                                    color: warnaTeksStatus(
                                      nilai(data!['status']),
                                    ),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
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
}
