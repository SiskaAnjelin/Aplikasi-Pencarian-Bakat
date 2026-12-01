import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahJadwalPage extends StatefulWidget {
  const TambahJadwalPage({super.key});

  @override
  State<TambahJadwalPage> createState() => _TambahJadwalPageState();
}

class _TambahJadwalPageState extends State<TambahJadwalPage> {
  final supabase = Supabase.instance.client;
  final formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final waktuController = TextEditingController();
  final tempatController = TextEditingController();
  final deskripsiController = TextEditingController();

  static const Color purple = Color(0xFF6C5CFF);
  static const Color darkPurple = Color(0xFF29264F);

  DateTime? tanggal;
  dynamic idGuru;
  dynamic idBakat;

  List<Map<String, dynamic>> daftarGuru = [];
  List<Map<String, dynamic>> daftarBakat = [];

  bool loadingData = true;
  bool menyimpan = false;
  String errorData = '';

  @override
  void initState() {
    super.initState();
    ambilPilihan();
  }

  @override
  void dispose() {
    namaController.dispose();
    waktuController.dispose();
    tempatController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  Future<void> ambilPilihan() async {
    try {
      final hasilGuru = await supabase
          .from('guru')
          .select('id_guru, nama_guru')
          .order('nama_guru');

      final hasilBakat = await supabase
          .from('bakat')
          .select('id_bakat, nama_bakat')
          .order('nama_bakat');

      if (!mounted) return;

      setState(() {
        daftarGuru = List<Map<String, dynamic>>.from(hasilGuru);
        daftarBakat = List<Map<String, dynamic>>.from(hasilBakat);
        loadingData = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingData = false;
        errorData = e.toString();
      });
    }
  }

  Future<void> pilihTanggal() async {
    final sekarang = DateTime.now();

    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal ?? sekarang,
      firstDate: DateTime(sekarang.year - 1),
      lastDate: DateTime(sekarang.year + 5),
    );

    if (hasil != null && mounted) {
      setState(() {
        tanggal = hasil;
      });
    }
  }

  String tanggalTerpilih() {
    if (tanggal == null) return 'Pilih tanggal kegiatan';

    return '${tanggal!.day.toString().padLeft(2, '0')}/'
        '${tanggal!.month.toString().padLeft(2, '0')}/'
        '${tanggal!.year}';
  }

  Future<void> simpanJadwal() async {
    if (!formKey.currentState!.validate()) return;

    if (tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal kegiatan.'),
        ),
      );
      return;
    }

    if (idGuru == null || idBakat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih Guru Juri dan Bidang Bakat.'),
        ),
      );
      return;
    }

    setState(() {
      menyimpan = true;
    });

    try {
      await supabase.from('jadwal_kegiatan').insert({
        'nama_kegiatan': namaController.text.trim(),
        'tanggal':
            '${tanggal!.year.toString().padLeft(4, '0')}-'
            '${tanggal!.month.toString().padLeft(2, '0')}-'
            '${tanggal!.day.toString().padLeft(2, '0')}',
        'waktu': waktuController.text.trim(),
        'tempat': tempatController.text.trim(),
        'deskripsi_kegiatan': deskripsiController.text.trim(),
        'id_guru': idGuru,
        'id_bakat': idBakat,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jadwal berhasil disimpan ke Supabase.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan jadwal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  InputDecoration dekorasi(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: purple),
      filled: true,
      fillColor: const Color(0xFFF7F7FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text('Tambah Jadwal'),
      ),
      body: loadingData
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : errorData.isNotEmpty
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
                          'Gagal mengambil data Guru dan Bakat dari Supabase.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          errorData,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              loadingData = true;
                              errorData = '';
                            });
                            ambilPilihan();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Informasi Jadwal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: darkPurple,
                        ),
                      ),
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: namaController,
                        decoration: dekorasi(
                          'Nama Kegiatan',
                          Icons.event,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama kegiatan wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      InkWell(
                        onTap: pilihTanggal,
                        child: InputDecorator(
                          decoration: dekorasi(
                            'Tanggal',
                            Icons.calendar_month,
                          ),
                          child: Text(
                            tanggalTerpilih(),
                            style: TextStyle(
                              color: tanggal == null
                                  ? Colors.black54
                                  : darkPurple,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: waktuController,
                        decoration: dekorasi(
                          'Waktu',
                          Icons.access_time,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Waktu wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: tempatController,
                        decoration: dekorasi(
                          'Tempat',
                          Icons.location_on_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Tempat wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      DropdownButtonFormField<dynamic>(
                        value: idGuru,
                        isExpanded: true,
                        decoration: dekorasi(
                          'Guru Juri',
                          Icons.person_outline,
                        ),
                        items: daftarGuru.map((guru) {
                          return DropdownMenuItem<dynamic>(
                            value: guru['id_guru'],
                            child: Text(
                              (guru['nama_guru'] ?? '-').toString(),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            idGuru = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Guru Juri wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      DropdownButtonFormField<dynamic>(
                        value: idBakat,
                        isExpanded: true,
                        decoration: dekorasi(
                          'Bidang Bakat',
                          Icons.category_outlined,
                        ),
                        items: daftarBakat.map((bakat) {
                          return DropdownMenuItem<dynamic>(
                            value: bakat['id_bakat'],
                            child: Text(
                              (bakat['nama_bakat'] ?? '-').toString(),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            idBakat = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Bidang Bakat wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: deskripsiController,
                        maxLines: 4,
                        decoration: dekorasi(
                          'Deskripsi Kegiatan',
                          Icons.description_outlined,
                        ),
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: menyimpan ? null : simpanJadwal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: menyimpan
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Simpan Jadwal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
