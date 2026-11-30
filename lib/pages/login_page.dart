
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final supabase = Supabase.instance.client;

  bool _obscurePassword = true;
  bool _isLoading = false;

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
  // PROSES LOGIN DAN PENGECEKAN ROLE
  // ------------------------------------------------------------------

  Future<void> _handleLogin() async {
    final email = _usernameController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage(
        'Email dan password tidak boleh kosong!',
        Colors.red,
      );
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authResponse = await supabase.auth.signInWithPassword(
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

      // CEK SISWA
      final siswa = await supabase
          .from('siswa')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      debugPrint('DATA SISWA: $siswa');

      if (siswa != null) {
        dashboard = '/dashboard_siswa';
      } else {
        // CEK GURU
        final guru = await supabase
            .from('guru')
            .select()
            .eq('user_id', userId)
            .maybeSingle();

        debugPrint('DATA GURU: $guru');

        if (guru != null) {
          dashboard = '/dashboard_guru';
        } else {
          // CEK ADMIN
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

      if (!mounted) return;

      if (dashboard != null) {
        debugPrint('DASHBOARD: $dashboard');

        Navigator.pushNamedAndRemoveUntil(
          context,
          dashboard,
          (route) => false,
        );
      } else {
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
  // HUBUNGI ADMIN VIA WHATSAPP
  // ------------------------------------------------------------------

  Future<void> _hubungiAdmin() async {
    const nomorAdmin = '6282229968764';

    const pesan =
        'Halo Admin Niskala, saya ingin meminta bantuan '
        'terkait akun aplikasi Niskala.';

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

  // ------------------------------------------------------------------
  // SNACKBAR
  // ------------------------------------------------------------------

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
  // TAMPILAN LOGIN
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Mencegah halaman bergeser ketika keyboard muncul.
      resizeToAvoidBottomInset: false,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                // ----------------------------------------------------
                // FORM LOGIN
                // ----------------------------------------------------

                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                    ),
                    child: LayoutBuilder(
                      builder: (context, innerConstraints) {
                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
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
                                        shape:
                                            RoundedRectangleBorder(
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

                // ----------------------------------------------------
                // LINGKARAN UNGU - POSISI TETAP
                // ----------------------------------------------------

                Positioned(
                  top: 15,
                  right: -35,
                  child: IgnorePointer(
                    child: Container(
                      width: 85,
                      height: 85,
                      decoration: BoxDecoration(
                        color: purple,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),

                // ----------------------------------------------------
                // BINTANG KUNING - POSISI TETAP
                // ----------------------------------------------------

                Positioned(
                  bottom: 115,
                  left: 25,
                  child: IgnorePointer(
                    child: Icon(
                      Icons.star_rounded,
                      size: 35,
                      color: yellow,
                    ),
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
