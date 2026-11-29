// ------------------------------------------------------------------
// HALAMAN: TAMBAH / EDIT GURU JURI
// Dipakai untuk dua mode: tambah baru dan edit data yang sudah ada.
// Mode ditentukan dari prop guruData — kalau null berarti tambah baru.
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahGuruPage extends StatefulWidget {
  final Map<String, dynamic>? guruData;

  const TambahGuruPage({
    super.key,
    this.guruData,
  });

  @override
  State<TambahGuruPage> createState() => _TambahGuruPageState();
}

class _TambahGuruPageState extends State<TambahGuruPage> {
  // ==========================================
  // WARNA APLIKASI
  // ==========================================

  static const Color purple = Color(0xFF6C5CE7);
  static const Color background = Color(0xFFF8F9FE);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color green = Color(0xFF75C9A5);
  static const Color red = Color(0xFFF28B91);

  // ==========================================
  // KONEKSI SUPABASE DAN CONTROLLER INPUT
  // ==========================================

  final supabase = Supabase.instance.client;

  final _namaController = TextEditingController();
  final _nipController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _sekolahController = TextEditingController();

  // Indikator proses penyimpanan sedang berjalan
  bool _isSaving = false;

  // true kalau guruData dikirim dari halaman sebelumnya (mode edit)
  bool get isEdit => widget.guruData != null;

  @override
  void initState() {
    super.initState();

    // Kalau mode edit, isi controller dari data yang sudah ada
    if (isEdit) {
      final data = widget.guruData!;

      _namaController.text =
          (data['nama_guru'] ?? '').toString();

      _nipController.text =
          (data['nip'] ?? '').toString();

      _deskripsiController.text =
          (data['deskripsi'] ?? '').toString();

      _sekolahController.text =
          (data['sekolah'] ?? '').toString();
    }
  }

  // Tampilkan snackbar notifikasi singkat
  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // ------------------------------------------------------------------
  // SIMPAN DATA GURU: validasi dulu, baru insert atau update ke Supabase
  // ------------------------------------------------------------------
  Future<void> _saveGuru() async {
    final nama = _namaController.text.trim();
    final nip = _nipController.text.trim();
    final deskripsi = _deskripsiController.text.trim();
    final sekolah = _sekolahController.text.trim();

    // Validasi field wajib diisi sebelum lanjut
    if (nama.isEmpty) {
      _showMessage('Nama guru wajib diisi!', red);
      return;
    }

    if (deskripsi.isEmpty) {
      _showMessage('Deskripsi mata pelajaran wajib diisi!', red);
      return;
    }

    if (sekolah.isEmpty) {
      _showMessage('Nama sekolah wajib diisi!', red);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Payload disesuaikan dengan kolom tabel guru.
      final Map<String, dynamic> dataGuru = {
        'nama_guru': nama,
        'nip': nip.isEmpty ? null : nip,
        'deskripsi': deskripsi,
        'sekolah': sekolah,
      };

      if (isEdit) {
        // Update baris yang sudah ada berdasarkan id_guru
        final idGuru = widget.guruData!['id_guru'];

        if (idGuru == null) {
          throw Exception('ID guru tidak ditemukan.');
        }

        await supabase
            .from('guru')
            .update(dataGuru)
            .eq('id_guru', idGuru);
      } else {
        // Insert baris baru ke tabel guru
        await supabase
            .from('guru')
            .insert(dataGuru);
      }

      if (!mounted) return;

      _showMessage(
        isEdit
            ? 'Data guru berhasil diperbarui!'
            : 'Guru berhasil ditambahkan!',
        green,
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Gagal menyimpan data guru: $e',
        red,
      );

      setState(() {
        _isSaving = false;
      });
    }
  }

  // Dekorasi input field yang konsisten di semua form
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Colors.grey,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: purple,
          width: 1.5,
        ),
      ),
    );
  }

  // Label di atas setiap field input
  Widget _label(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: darkPurple,
        ),
      ),
    );
  }

  // Komponen TextField yang dipakai berulang di seluruh form
  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    TextCapitalization capitalization =
        TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textCapitalization: capitalization,
      style: const TextStyle(
        fontSize: 14,
        color: darkPurple,
      ),
      decoration: _inputDecoration(hint),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nipController.dispose();
    _deskripsiController.dispose();
    _sekolahController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // BUILD: Tampilan form tambah/edit guru
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              child: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: darkPurple,
                    size: 20,
                  ),
                ),
                title: Text(
                  isEdit ? 'Edit Guru Juri' : 'Tambah Guru Juri',
                  style: const TextStyle(
                    color: darkPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Batasi lebar form supaya tidak terlalu melebar di tablet
                  final double contentWidth =
                      constraints.maxWidth > 700
                          ? 600
                          : constraints.maxWidth;

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 22,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: contentWidth,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            // Banner info atas form
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE9FF),
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.school_rounded,
                                    color: purple,
                                    size: 27,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      isEdit
                                          ? 'Perbarui informasi data guru.'
                                          : 'Lengkapi informasi guru baru.',
                                      style: const TextStyle(
                                        color: darkPurple,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Nama guru
                            _label('Nama Guru *'),
                            _textField(
                              controller: _namaController,
                              hint: 'Contoh: Pak Aris, S.Pd',
                              capitalization:
                                  TextCapitalization.words,
                            ),

                            const SizedBox(height: 20),

                            // NIP
                            _label('NIP / NUPTK'),
                            _textField(
                              controller: _nipController,
                              hint: 'Masukkan NIP / NUPTK',
                              keyboardType: TextInputType.number,
                            ),

                            const SizedBox(height: 20),

                            // Deskripsi mata pelajaran
                            _label('Deskripsi Mata Pelajaran *'),
                            _textField(
                              controller: _deskripsiController,
                              hint: 'Contoh: Pemrograman Perangkat Lunak',
                              capitalization:
                                  TextCapitalization.sentences,
                              maxLines: 3,
                            ),

                            const SizedBox(height: 20),

                            // Sekolah
                            _label('Mengajar di Sekolah *'),
                            _textField(
                              controller: _sekolahController,
                              hint: 'Contoh: SMK Negeri 8 Malang',
                              capitalization:
                                  TextCapitalization.words,
                            ),

                            const SizedBox(height: 32),

                            // Tombol simpan — disable saat proses sedang berjalan
                            SizedBox(
                              width: double.infinity,
                              height: 49,
                              child: ElevatedButton(
                                onPressed:
                                    _isSaving ? null : _saveGuru,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purple,
                                  disabledBackgroundColor:
                                      purple.withOpacity(0.6),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 21,
                                        height: 21,
                                        child:
                                            CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            isEdit
                                                ? Icons.save_rounded
                                                : Icons.person_add_alt_1_rounded,
                                            size: 19,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            isEdit
                                                ? 'Simpan Perubahan'
                                                : 'Simpan Data Guru',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight:
                                                  FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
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
