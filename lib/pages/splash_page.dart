
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // Palet warna Niskala
  static const Color purple = Color(0xFF6C5CFF);
  static const Color yellow = Color(0xFFFFC857);
  static const Color darkPurple = Color(0xFF29264F);

  bool _isPressed = false;

  // ------------------------------------------------------------------
  // NAVIGASI KE LOGIN
  // ------------------------------------------------------------------

  Future<void> _openLogin() async {
    if (_isPressed) return;

    setState(() {
      _isPressed = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 250),
    );

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      '/login',
    );
  }

  // ------------------------------------------------------------------
  // TAMPILAN SPLASH SCREEN
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            return SizedBox.expand(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _openLogin,
                child: Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    // BACKGROUND PUTIH
                    const ColoredBox(
                      color: Colors.white,
                    ),

                    // LINGKARAN KUNING KANAN ATAS
                    Positioned(
                      top: -screenHeight * 0.045,
                      right: -screenWidth * 0.08,
                      child: _circle(
                        screenWidth * 0.38,
                        yellow,
                      ),
                    ),

                    // LINGKARAN UNGU KIRI BAWAH
                    Positioned(
                      left: -screenWidth * 0.14,
                      bottom: screenHeight * 0.04,
                      child: _circle(
                        screenWidth * 0.36,
                        purple,
                      ),
                    ),

                    // KONTEN UTAMA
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
                              // LOGO NISKALA
                              Image.asset(
                                'assets/images/logo_niskala.png',
                                width: screenWidth * 0.52,
                                height: screenHeight * 0.22,
                                fit: BoxFit.contain,
                              ),

                              // NAMA APLIKASI DAN SLOGAN
                              Transform.translate(
                                offset: Offset(
                                  0,
                                  -screenHeight * 0.015,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // NAMA APLIKASI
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

                                    // SLOGAN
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

                                    // PETUNJUK MASUK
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

                    // EFEK SENTUH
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
            );
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // DEKORASI LINGKARAN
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
