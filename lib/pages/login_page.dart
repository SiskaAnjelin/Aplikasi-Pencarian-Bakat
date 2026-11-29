// ------------------------------------------------------------------
// HALAMAN: LOGIN MULTI-ROLE (SISWA, GURU, ADMIN)
// Autentikasi email & password menggunakan Supabase Auth,
// kemudian mengecek role akun di database untuk navigasi ke dashboard tujuan.
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controller untuk input email dan password
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final supabase = Supabase.instance.client;

  // State untuk toggle visibilitas password dan indikator loading
  bool _obscurePassword = true;
  bool _isLoading = false;

  // Warna tema halaman login
  final Color purple = const Color(0xFF6C5CFF);
  final Color yellow = const Color(0xFFFFC857);
  final Color darkPurple = const Color(0xFF29264F);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // 1. PROSES AUTENTIKASI DAN PENGECEKAN ROLE
  // ------------------------------------------------------------------
  Future<void> _handleLogin() async {
    final email = _usernameController.text.trim();
    final password = _passwordController.text;

    // Validasi input tidak boleh kosong
    if (email.isEmpty || password.isEmpty) {
      _showMessage(
        'Email dan password tidak boleh kosong!',
        Colors.red,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Autentikasi akun ke Supabase Auth
      final authResponse =
          await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = authResponse.user;

      if (user == null) {
        throw Exception('Akun tidak ditemukan.');
      }

      final userId = user.id;

      debugPrint('UID LOGIN: $userId');
      debugPrint('EMAIL LOGIN: ${user.email}');

      String? dashboard;

      // 2. Cek apakah akun terdaftar di tabel Siswa
      final siswa = await supabase
          .from('siswa')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      debugPrint('DATA SISWA: $siswa');

      if (siswa != null) {
        dashboard = '/dashboard_siswa';
      } else {
        // 3. Jika bukan siswa, cek di tabel Guru
        final guru = await supabase
            .from('guru')
            .select()
            .eq('user_id', userId)
            .maybeSingle();

        debugPrint('DATA GURU: $guru');

        if (guru != null) {
          dashboard = '/dashboard_guru';
        } else {
          // 4. Jika bukan guru, cek di tabel Admin
          final admin = await supabase
              .from('admin')
              .select()
              .eq('user_id', userId)
              .maybeSingle();

          debugPrint('DATA ADMIN: $admin');

          if (admin != null) {
            dashboard = '/dashboard_admin';
          }
        }
      }

      // 5. Arahkan user ke dashboard sesuai role yang ditemukan
      if (!mounted) return;

      if (dashboard != null) {
        debugPrint('DASHBOARD: $dashboard');

        // Pindah ke dashboard dan hapus halaman login dari riwayat navigasi
        Navigator.pushNamedAndRemoveUntil(
          context,
          dashboard,
          (route) => false,
        );
      } else {
        // Logout jika akun ada di Supabase Auth tapi belum punya role di database
        await supabase.auth.signOut();

        if (!mounted) return;

        _showMessage(
          'Akun belum terdaftar sebagai Siswa, Guru, atau Admin!',
          Colors.red,
        );
      }
    } on AuthException catch (e) {
      _showMessage(
        'Login gagal: ${e.message}',
        Colors.red,
      );
    } on PostgrestException catch (e) {
      _showMessage(
        'Gagal mengambil data Supabase: ${e.message}',
        Colors.red,
      );
    } catch (e) {
      debugPrint('ERROR LOGIN: $e');

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------------
  // 2. BANTUAN KONTAK ADMIN VIA WHATSAPP
  // ------------------------------------------------------------------
  Future<void> _hubungiAdmin() async {
    const nomorAdmin = '6282229968764';

    const pesan =
        'Halo Admin Niskala, saya ingin meminta bantuan '
        'terkait akun aplikasi Niskala.';

    // Buka aplikasi WhatsApp dengan pesan default
    final url = Uri.parse(
      'https://wa.me/$nomorAdmin?text=${Uri.encodeComponent(pesan)}',
    );

    try {
      final berhasil = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && mounted) {
        _showMessage(
          'Tidak dapat membuka WhatsApp.',
          Colors.red,
        );
      }
    } catch (e) {
      debugPrint('ERROR WHATSAPP: $e');

      if (mounted) {
        _showMessage(
          'Gagal membuka WhatsApp.',
          Colors.red,
        );
      }
    }
  }

  // Menampilkan notifikasi SnackBar
  void _showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ------------------------------------------------------------------
  // 3. TAMPILAN ANTARMUKA (FORM LOGIN)
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                // FORM LOGIN
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                    ),
                    child: LayoutBuilder(
                      builder: (context, innerConstraints) {
                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: innerConstraints.maxHeight,
                                ),
                                child: IntrinsicHeight(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // JUDUL
                                      Text(
                                        'Selamat Datang!',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: darkPurple,
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      Text(
                                        'Silakan masuk dengan akun\n'
                                        'yang telah terdaftar!',
                                        style: TextStyle(
                                          fontSize: 12,
                                          height: 1.5,
                                          color: darkPurple,
                                        ),
                                      ),

                                      const SizedBox(height: 22),

                                      // EMAIL
                                      TextField(
                                        controller: _usernameController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction:
                                            TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.email,
                                        ],
                                        decoration: InputDecoration(
                                          hintText: 'Email',
                                          hintStyle: const TextStyle(
                                            fontSize: 14,
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.email_outlined,
                                            size: 16,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                          enabledBorder:
                                              OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            borderSide: BorderSide(
                                              color: darkPurple,
                                              width: 0.6,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      // PASSWORD
                                      TextField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction:
                                            TextInputAction.done,
                                        autofillHints: const [
                                          AutofillHints.password,
                                        ],
                                        onSubmitted: (_) {
                                          if (!_isLoading) {
                                            _handleLogin();
                                          }
                                        },
                                        decoration: InputDecoration(
                                          hintText: 'Password',
                                          hintStyle: const TextStyle(
                                            fontSize: 14,
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.lock,
                                            size: 16,
                                          ),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                              size: 16,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                          enabledBorder:
                                              OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            borderSide: BorderSide(
                                              color: darkPurple,
                                              width: 0.6,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 32),

                                      // TOMBOL LOGIN
                                      SizedBox(
                                        width: double.infinity,
                                        height: 38,
                                        child: ElevatedButton(
                                          onPressed: _isLoading
                                              ? null
                                              : _handleLogin,
                                          style:
                                              ElevatedButton.styleFrom(
                                            backgroundColor: purple,
                                            foregroundColor: Colors.white,
                                            disabledBackgroundColor:
                                                purple.withOpacity(0.6),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          child: _isLoading
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : const Text(
                                                  'Login',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                                ),
                                        ),
                                      ),

                                      const SizedBox(height: 18),

                                      // HUBUNGI ADMIN
                                      Center(
                                        child: Wrap(
                                          alignment:
                                              WrapAlignment.center,
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              'Belum punya akun atau lupa password?',
                                              style: TextStyle(
                                                color: darkPurple,
                                                fontSize: 11,
                                              ),
                                            ),

                                            GestureDetector(
                                              onTap: _hubungiAdmin,
                                              child: const Text(
                                                'Hubungi Admin',
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 11,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  decoration:
                                                      TextDecoration
                                                          .underline,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 24),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // LINGKARAN UNGU
                    Positioned(
                      top: 15,
                      right: -35,
                      child: Container(
                        width: 85,
                        height: 85,
                        decoration: BoxDecoration(
                          color: purple,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),

                    // BINTANG KUNING
                    Positioned(
                      bottom: 115,
                      left: 25,
                      child: Icon(
                        Icons.star_rounded,
                        size: 35,
                        color: yellow,
                      ),
                    ),
                  ],
                );
          },
        ),
      ),
    );
  }
}