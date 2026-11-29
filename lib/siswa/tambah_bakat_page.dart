// ------------------------------------------------------------------
// HALAMAN: FORM PENGAJUAN BAKAT BARU (SISWA)
// Memungkinkan siswa mengajukan bakat baru ke sistem.
// Menyimpan master bakat baru ke tabel 'bakat', lalu membuat relasi
// pengajuan di tabel 'pengajuan_bakat' dengan status default 'Menunggu'.
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahBakatPage extends StatefulWidget {
  const TambahBakatPage({super.key});

  @override
  State<TambahBakatPage> createState() => _TambahBakatPageState();
}

class _TambahBakatPageState extends State<TambahBakatPage> {
  // Palet warna halaman form
  static const Color purple = Color(0xFF6C63FF);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color green = Color(0xFF75C9A5);
  static const Color red = Color(0xFFF28B91);

  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  // Controller untuk input teks nama bakat dan deskripsi
  final TextEditingController _namaBakatController =
      TextEditingController();
  final TextEditingController _deskripsiController =
      TextEditingController();

  Map<String, dynamic>? _dataSiswa;
  String? _selectedKategori;

  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _kategoriBakat = [
    'Seni',
    'Akademik',
    'Olahraga',
    'Musik',
  ];

  @override
  void initState() {
    super.initState();
    _loadDataSiswa();
  }

  @override
  void dispose() {
    _namaBakatController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // 1. QUERY SUPABASE: Ambil profil siswa untuk mengisi data form otomatis
  // ------------------------------------------------------------------
  Future<void> _loadDataSiswa() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      // Ambil ID dan nama siswa yang sedang login
      final data = await supabase
          .from('siswa')
          .select('id_siswa, nama_siswa, kelas')
          .eq('user_id', user.id)
          .maybeSingle();

      if (data == null) {
        throw Exception('Data siswa tidak ditemukan.');
      }

      if (!mounted) return;

      setState(() {
        _dataSiswa = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Gagal mengambil data siswa: $e', red);
    }
  }

  // Helper menampilkan pesan notifikasi di layar
  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // 2. PROSES SIMPAN BAKAT DAN PENGAJUAN KE DATABASE
  // ------------------------------------------------------------------
  Future<void> _simpanBakat() async {
    // Validasi kelengkapan form
    if (!_formKey.currentState!.validate()) return;

    if (_dataSiswa == null) {
      _showMessage('Data siswa belum berhasil dimuat.', red);
      return;
    }

    if (_selectedKategori == null) {
      _showMessage('Silakan pilih kategori bakat!', red);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Silakan login terlebih dahulu.');
      }

      final idSiswa = _dataSiswa!['id_siswa'];

      // 1. Simpan master bakat baru ke tabel 'bakat'
      final dataBakat = await supabase
          .from('bakat')
          .insert({
            'nama_bakat': _namaBakatController.text.trim(),
            'kategori': _selectedKategori,
            'deskripsi': _deskripsiController.text.trim(),
          })
          .select('id_bakat')
          .single();

      // 2. Simpan catatan pengajuan bakat ke tabel 'pengajuan_bakat'
      await supabase.from('pengajuan_bakat').insert({
        'id_siswa': idSiswa,
  'id_bakat': dataBakat['id_bakat'],
  'status': 'Menunggu',
});

      if (!mounted) return;

      _showMessage(
        'Pengajuan bakat berhasil dikirim!',
        green,
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Gagal menyimpan pengajuan: $e',
        red,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: darkPurple,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label tidak boleh kosong';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
            filled: true,
            fillColor: const Color(0xFFF8F7FF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE8E5FF),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: purple,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSiswa() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: lightPurple,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.person_outline,
                color: purple,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Data Siswa',
                style: TextStyle(
                  color: darkPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _dataSiswa?['nama_siswa']?.toString() ?? '-',
            style: const TextStyle(
              color: darkPurple,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelas ${_dataSiswa?['kelas']?.toString() ?? '-'}',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKategori() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Kategori Bakat'),
        DropdownButtonFormField<String>(
          value: _selectedKategori,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'Pilih kategori bakat',
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
            filled: true,
            fillColor: const Color(0xFFF8F7FF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE8E5FF),
              ),
            ),
          ),
          items: _kategoriBakat.map((kategori) {
            return DropdownMenuItem<String>(
              value: kategori,
              child: Text(
                kategori,
                style: const TextStyle(fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedKategori = value;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Silakan pilih kategori bakat';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkPurple),
        title: const Text(
          'Tambah Bakat',
          style: TextStyle(
            color: darkPurple,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : _dataSiswa == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person_off_outlined,
                          size: 48,
                          color: purple,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Data siswa tidak ditemukan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: darkPurple),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _isLoading = true;
                            });
                            _loadDataSiswa();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: purple,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Yuk, Tambahkan Bakatmu!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Ceritakan bakat dan kemampuan yang kamu miliki.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        _buildDataSiswa(),

                        const SizedBox(height: 22),

                        _buildTextField(
                          label: 'Nama Bakat',
                          hint: 'Contoh: Menggambar',
                          controller: _namaBakatController,
                        ),

                        const SizedBox(height: 18),

                        _buildKategori(),

                        const SizedBox(height: 18),

                        _buildTextField(
                          label: 'Deskripsi Bakat',
                          hint: 'Ceritakan bakat dan kemampuanmu...',
                          controller: _deskripsiController,
                          maxLines: 4,
                        ),

                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isSaving
                                ? null
                                : _simpanBakat,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: purple,
                              disabledBackgroundColor:
                                  purple.withOpacity(0.5),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 21,
                                    height: 21,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Kirim Pengajuan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
    );
  }
}
