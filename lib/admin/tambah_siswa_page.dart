// ------------------------------------------------------------------
// HALAMAN: TAMBAH / EDIT DATA SISWA
// Dua mode: tambah baru (siswaData null) dan edit (siswaData terisi).
// Kelas dibangkitkan dinamis dari kombinasi tingkat + jurusan + rombel.
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahSiswaPage extends StatefulWidget {
  final Map<String, dynamic>? siswaData;

  const TambahSiswaPage({
    super.key,
    this.siswaData,
  });

  @override
  State<TambahSiswaPage> createState() => _TambahSiswaPageState();
}

class _TambahSiswaPageState extends State<TambahSiswaPage> {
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
  final _noHpController = TextEditingController();

  // Nilai dropdown default
  String _selectedKelas = 'X RPL A';
  String _selectedJurusan = 'RPL';
  String _selectedJenisKelamin = 'Laki-laki';

  // Indikator proses penyimpanan sedang berjalan
  bool _isSaving = false;

  // ==========================================
  // DAFTAR PILIHAN DROPDOWN
  // ==========================================

  // Daftar pilihan dropdown jurusan, tingkat, jenis kelamin
  final List<String> _jurusan = [
    'RPL',
    'TKJ',
    'ELIN',
    'METRO',
  ];

  final List<String> _tingkat = [
    'X',
    'XI',
    'XII',
  ];

  final List<String> _jenisKelamin = [
    'Laki-laki',
    'Perempuan',
  ];

  // true kalau siswaData ada (mode edit)
  bool get isEdit => widget.siswaData != null;

  // RPL & TKJ punya 4 rombel (A-D), jurusan lain cuma 2 (A-B)
  List<String> get _rombel {
    if (_selectedJurusan == 'RPL' ||
        _selectedJurusan == 'TKJ') {
      return ['A', 'B', 'C', 'D'];
    }

    return ['A', 'B'];
  }

  // Bangkitkan semua kombinasi kelas berdasarkan tingkat + jurusan + rombel
  List<String> get _kelas {
    final List<String> hasil = [];

    for (final tingkat in _tingkat) {
      for (final rombel in _rombel) {
        hasil.add('$tingkat $_selectedJurusan $rombel');
      }
    }

    return hasil;
  }

  @override
  void initState() {
    super.initState();

    // Kalau mode edit, pre-fill semua field dari data siswa yang ada
    if (isEdit) {
      final data = widget.siswaData!;

      _namaController.text =
          (data['nama_siswa'] ?? '').toString();

      _noHpController.text =
          (data['no_hp'] ?? '').toString();

      _selectedJurusan =
          (data['jurusan'] ?? 'RPL').toString().toUpperCase();

      // Fallback kalau jurusan dari database tidak ada di daftar
      if (!_jurusan.contains(_selectedJurusan)) {
        _selectedJurusan = 'RPL';
      }

      final jenisKelamin =
          (data['jenis_kelamin'] ?? 'Laki-laki').toString();

      _selectedJenisKelamin =
          _jenisKelamin.contains(jenisKelamin)
              ? jenisKelamin
              : 'Laki-laki';

      // Parse kelas lama ke format yang dipakai dropdown
      final kelasLama =
          (data['kelas'] ?? 'X RPL A')
              .toString()
              .trim()
              .toUpperCase();

      final parts = kelasLama.split(RegExp(r'\s+'));

      if (parts.length >= 3 &&
          _tingkat.contains(parts[0])) {
        if (_jurusan.contains(parts[1])) {
          _selectedJurusan = parts[1];
        }

        final kelasBaru =
            '${parts[0]} $_selectedJurusan ${parts.last}';

        _selectedKelas = _kelas.contains(kelasBaru)
            ? kelasBaru
            : 'X $_selectedJurusan A';
      }
    }
  }

  // Tampilkan snackbar notifikasi
  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // ------------------------------------------------------------------
  // SIMPAN KE SUPABASE: validasi → insert/update tergantung mode
  // ------------------------------------------------------------------
  Future<void> _saveToSupabase() async {
    final nama = _namaController.text.trim();
    final noHp = _noHpController.text.trim();

    // Validasi field wajib sebelum menyimpan
    if (nama.isEmpty) {
      _showMessage('Nama siswa wajib diisi!', red);
      return;
    }

    if (!_kelas.contains(_selectedKelas)) {
      _showMessage('Silakan pilih kelas yang valid!', red);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final Map<String, dynamic> payload = {
        'nama_siswa': nama,
        'no_hp': noHp.isEmpty ? null : noHp,
        'jurusan': _selectedJurusan,
        'kelas': _selectedKelas,
        'jenis_kelamin': _selectedJenisKelamin,
      };

      if (isEdit) {
        // Update baris yang sudah ada berdasarkan id_siswa
        final idSiswa = widget.siswaData!['id_siswa'];

        if (idSiswa == null) {
          throw Exception('ID siswa tidak ditemukan.');
        }

        await supabase
            .from('siswa')
            .update(payload)
            .eq('id_siswa', idSiswa);
      } else {
        // Insert data siswa baru ke tabel
        await supabase
            .from('siswa')
            .insert(payload);
      }

      if (!mounted) return;

      _showMessage(
        isEdit
            ? 'Data siswa berhasil diperbarui!'
            : 'Data siswa berhasil ditambahkan!',
        green,
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan data: $e', red);

      setState(() {
        _isSaving = false;
      });
    }
  }

  // Dekorasi input field yang konsisten di seluruh form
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
        horizontal: 14,
        vertical: 14,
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

  // Label di atas field input
  Widget _label(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: darkPurple,
        ),
      ),
    );
  }

  // Komponen dropdown yang dipakai berulang di form ini
  Widget _dropdown(
    List<String> items,
    String currentValue,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(currentValue)
              ? currentValue
              : items.first,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: purple,
          ),
          style: const TextStyle(
            fontSize: 13,
            color: darkPurple,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // Field jenis kelamin dengan ikon dekoratif di kiri
  Widget _jenisKelaminField() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: purple,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jenis Kelamin',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 7),
                _dropdown(
                  _jenisKelamin,
                  _selectedJenisKelamin,
                  (value) {
                    if (value != null) {
                      setState(() {
                        _selectedJenisKelamin = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // BUILD: Tampilan form tambah/edit siswa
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
                    size: 19,
                  ),
                ),
                title: Text(
                  isEdit
                      ? 'Edit Data Siswa'
                      : 'Tambah Data Siswa',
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
                          ? 650
                          : constraints.maxWidth;

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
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
                              padding: const EdgeInsets.all(14),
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
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isEdit
                                          ? 'Perbarui informasi data siswa.'
                                          : 'Lengkapi informasi siswa baru.',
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

                            const SizedBox(height: 20),

                            _label('Nama Siswa *'),
                            TextField(
                              controller: _namaController,
                              textCapitalization:
                                  TextCapitalization.words,
                              style: const TextStyle(fontSize: 14),
                              decoration: _inputDecoration(
                                'Contoh: Alya Nasmi',
                              ),
                            ),

                            const SizedBox(height: 17),

                            _label('Nomor HP / WhatsApp'),
                            TextField(
                              controller: _noHpController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontSize: 14),
                              decoration: _inputDecoration(
                                'Contoh: 08123456789',
                              ),
                            ),

                            const SizedBox(height: 17),

                            _label('Jenis Kelamin *'),
                            _dropdown(
                              _jenisKelamin,
                              _selectedJenisKelamin,
                              (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedJenisKelamin = value;
                                  });
                                }
                              },
                            ),

                            const SizedBox(height: 17),

                            _label('Jurusan *'),
                            _dropdown(
                              _jurusan,
                              _selectedJurusan,
                              (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedJurusan = value;

                                    // Reset kelas ke rombel A saat jurusan berubah
                                    final tingkat =
                                        _selectedKelas.split(' ').first;

                                    final kelasBaru =
                                        '$tingkat $_selectedJurusan A';

                                    _selectedKelas =
                                        _kelas.contains(kelasBaru)
                                            ? kelasBaru
                                            : 'X $_selectedJurusan A';
                                  });
                                }
                              },
                            ),

                            const SizedBox(height: 17),

                            _label('Kelas *'),
                            _dropdown(
                              _kelas,
                              _selectedKelas,
                              (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedKelas = value;
                                  });
                                }
                              },
                            ),

                            const SizedBox(height: 28),

                            // Tombol simpan — disable saat proses berjalan
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isSaving
                                    ? null
                                    : _saveToSupabase,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purple,
                                  disabledBackgroundColor:
                                      purple.withOpacity(0.6),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(11),
                                  ),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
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
                                                : 'Simpan Data Siswa',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 18),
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
