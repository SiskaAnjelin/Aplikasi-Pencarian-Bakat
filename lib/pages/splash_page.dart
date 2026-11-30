
 // ------------------------------------------------------------------
 // HALAMAN: SPLASH SCREEN
 // Tampilan pembuka aplikasi saat pertama kali dijalankan.
 // Menampilkan logo Niskala, slogan, dan transisi ketuk menuju login.
 // Ukuran tampilan menyesuaikan area layar seperti halaman Login,
 // menggunakan SafeArea agar memiliki batas tampilan yang konsisten.
 // ------------------------------------------------------------------

import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // Palet warna dekorasi splash screen
  static const Color purple = Color(0xFF6C5CFF);
  static const Color yellow = Color(0xFFFFC857);
  static const Color darkPurple = Color(0xFF29264F);

  // Mencegah double tap saat animasi transisi ke halaman login
  bool _isPressed = false;

  // ------------------------------------------------------------------
  // Navigasi ke halaman login dengan sedikit delay animasi
  // ------------------------------------------------------------------
  void _openLogin() async {
    if (_isPressed) return;

    setState(() {
      _isPressed = true;
    });

    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    // Pindah ke login dan hapus splash dari tumpukan navigasi
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Menggunakan SafeArea seperti halaman Login
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Mengambil ukuran area layar yang tersedia
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            return SizedBox.expand(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _openLogin,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background dasar putih
                      const ColoredBox(
                        color: Colors.white,
                      ),

                      // Dekorasi lingkaran kuning di sudut kanan atas
                      Positioned(
                        top: -screenHeight * 0.045,
                        right: -screenWidth * 0.08,
                        child: _circle(
                          screenWidth * 0.38,
                          yellow,
                        ),
                      ),

                      // Dekorasi lingkaran ungu di sudut kiri bawah
                      Positioned(
                        left: -screenWidth * 0.14,
                        bottom: screenHeight * 0.04,
                        child: _circle(
                          screenWidth * 0.36,
                          purple,
                        ),
                      ),

                      // Dekorasi gelombang kuning di sudut kanan bawah
                      Positioned(
                        right: -screenWidth * 0.05,
                        bottom: -screenHeight * 0.015,
                        child: ClipPath(
                          clipper: BottomWaveClipper(),
                          child: Container(
                            width: screenWidth * 0.42,
                            height: screenHeight * 0.17,
                            color: yellow,
                          ),
                        ),
                      ),

                      // Konten utama: Logo, nama aplikasi, dan slogan
                      Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.06,
                              vertical: screenHeight * 0.04,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logo Niskala responsif
                                Image.asset(
                                  'assets/images/logo_niskala.png',
                                  width: screenWidth * 0.52,
                                  height: screenHeight * 0.22,
                                  fit: BoxFit.contain,
                                ),

                                // Nama aplikasi dan slogan
                                Transform.translate(
                                  offset: Offset(
                                    0,
                                    -screenHeight * 0.015,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Nama aplikasi
                                      Text(
                                        'Niskala',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.065,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.6,
                                          color: darkPurple,
                                        ),
                                      ),

                                      SizedBox(
                                        height: screenHeight * 0.006,
                                      ),

                                      // Slogan aplikasi
                                      Text(
                                        'Menemukan Potensi yang Belum Terlihat',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.031,
                                          fontWeight: FontWeight.w600,
                                          color: darkPurple,
                                        ),
                                      ),

                                      SizedBox(
                                        height: screenHeight * 0.02,
                                      ),

                                      // Petunjuk masuk ke halaman login
                                      Text(
                                        'Klik Disini Untuk Masuk',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.022,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Efek highlight transparan saat layar disentuh
                      IgnorePointer(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          color: Colors.black.withOpacity(
                            _isPressed ? 0.0 : 0.13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Helper widget untuk membuat dekorasi berbentuk lingkaran
  // ------------------------------------------------------------------
  static Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

// ------------------------------------------------------------------
// CUSTOM CLIPPER: BOTTOM WAVE
// Membuat bentuk gelombang kuning di sudut kanan bawah splash screen.
// ------------------------------------------------------------------
class BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..cubicTo(
        15,
        size.height * 0.55,
        size.width * 0.45,
        size.height * 0.75,
        size.width * 0.55,
        size.height * 0.35,
      )
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.05,
        size.width * 0.82,
        size.height * 0.05,
        size.width,
        0,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}