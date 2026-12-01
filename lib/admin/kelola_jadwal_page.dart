import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class KelolaJadwalPage extends StatefulWidget {
  const KelolaJadwalPage({super.key});

  @override
  State<KelolaJadwalPage> createState() => _KelolaJadwalPageState();
}

class _KelolaJadwalPageState extends State<KelolaJadwalPage> {
  final supabase = Supabase.instance.client;

  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF29264F);

  bool loading = true;
  String error = '';
  List<Map<String, dynamic>> jadwal = [];

  @override
  void initState() {
    super.initState();
    ambilJadwal();
  }

  Future<void> ambilJadwal() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = '';
    });

    try {
      final response = await supabase
          .from('jadwal_kegiatan')
          .select()
          .order('tanggal', ascending: true);

      final data = List<Map<String, dynamic>>.from(response);

      final guruIds = data
          .map((item) => item['id_guru'])
          .where((id) => id != null)
          .toSet()
          .toList();

      final bakatIds = data
          .map((item) => item['id_bakat'])
          .where((id) => id != null)
          .toSet()
          .toList();

      final Map<String, String> guruMap = {};
      final Map<String, String> bakatMap = {};

      if (guruIds.isNotEmpty) {
        final guruResponse = await supabase
            .from('guru')
            .select('id_guru, nama_guru')
            .inFilter('id_guru', guruIds);

        for (final guru in guruResponse) {
          guruMap[guru['id_guru'].toString()] =
              (guru['nama_guru'] ?? '-').toString();
        }
      }

      if (bakatIds.isNotEmpty) {
        final bakatResponse = await supabase
            .from('bakat')
            .select('id_bakat, nama_bakat')
            .inFilter('id_bakat', bakatIds);

        for (final bakat in bakatResponse) {
          bakatMap[bakat['id_bakat'].toString()] =
              (bakat['nama_bakat'] ?? '-').toString();
        }
      }

      final hasil = data.map((item) {
        final idGuru = item['id_guru']?.toString();
        final idBakat = item['id_bakat']?.toString();

        return {
          ...item,
          'nama_guru': idGuru == null ? '-' : guruMap[idGuru] ?? '-',
          'nama_bakat': idBakat == null ? '-' : bakatMap[idBakat] ?? '-',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        jadwal = hasil;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  String formatTanggal(dynamic value) {
    final tanggal = DateTime.tryParse(value?.toString() ?? '');
    if (tanggal == null) return '-';

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  Future<void> bukaTambahJadwal() async {
    final hasil = await Navigator.pushNamed(context, '/tambah_jadwal');

    if (hasil == true) {
      await ambilJadwal();
    }
  }

  Future<void> bukaDetailJadwal(dynamic idJadwal) async {
    final hasil = await Navigator.pushNamed(
      context,
      '/detail_jadwal',
      arguments: idJadwal,
    );

    if (hasil == true) {
      await ambilJadwal();
    }
  }

  Widget kartuJadwal(Map<String, dynamic> item) {
    final tanggal = DateTime.tryParse(item['tanggal']?.toString() ?? '');
    final status = (item['status'] ?? '-').toString();

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => bukaDetailJadwal(item['id_jadwal']),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEBFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tanggal?.day.toString() ?? '-',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                    Text(
                      tanggal?.month.toString() ?? '-',
                      style: const TextStyle(
                        fontSize: 11,
                        color: darkPurple,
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
                      (item['nama_kegiatan'] ?? '-').toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${formatTanggal(item['tanggal'])} • '
                      '${item['waktu'] ?? '-'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Guru: ${item['nama_guru']}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      'Bakat: ${item['nama_bakat']}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEBFF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 10,
                          color: purple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text(
          'Kelola Jadwal Penampilan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: bukaTambahJadwal,
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Jadwal'),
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
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal memuat jadwal dari Supabase.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: ambilJadwal,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : jadwal.isEmpty
                  ? RefreshIndicator(
                      onRefresh: ambilJadwal,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 180),
                          Icon(
                            Icons.event_busy,
                            size: 60,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Center(
                            child: Text('Belum ada jadwal penampilan.'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: ambilJadwal,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          16, 16, 16, 100,
                        ),
                        itemCount: jadwal.length,
                        itemBuilder: (context, index) {
                          return kartuJadwal(jadwal[index]);
                        },
                      ),
                    ),
    );
  }
}
