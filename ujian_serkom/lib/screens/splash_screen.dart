import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F3), // Warna latar belakang soft pink
      body: Stack(
        children: [
          // ─── 1. EFEK LELEHAN KRIM DI ATAS ───
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: const Size(double.infinity, 120),
              painter: _DripPainter(),
            ),
          ),

          // ─── 2. KONTEN UTAMA DI TENGAH ───
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // Bingkai Lingkaran untuk Logo (Isinya dikosongkan sementara)
                  Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F3),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE5989B).withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Efek bingkai gerigi/bunga di belakang logo
                        Icon(
                          Icons.stars_rounded,
                          size: 165,
                          color: const Color(0xFFE5989B).withOpacity(0.4),
                        ),
                        
                        // ─────────────────────────────────────────────────────────────
                        // 📌 TEMPAT LOGO ANDA (DIKOSONGKAN SEMENTARA)
                        // ─────────────────────────────────────────────────────────────
                        // Cara mengganti nanti (pilih salah satu):
                        // 1. Jika dari lokal asset: 
                        //    Image.asset('assets/images/nama_logo.png', width: 80, height: 80)
                        // 2. Jika dari link internet: 
                        //    Image.network('URL_LINK_LOGO_ANDA_DI_SINI', width: 80, height: 80)
                        // ─────────────────────────────────────────────────────────────
                        ClipOval(
                          child: Image.asset(
                            'assets/images/logo_tas.jpg',
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Nama Brand Toko Tas
                  const Text(
                    'Toko Arif\nTas Jaya',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cursive',
                      color: Color(0xFFD94A6A),
                      letterSpacing: 1.1,
                      height: 1.1,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Slogan / Tagline
                  const Text(
                    'Kualitas Terbaik, Gaya Masa Kini',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB5838D),
                      letterSpacing: 0.3,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // ─── 3. INDIKATOR TITIK (Dots) DI BAWAH ───
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDot(isActive: true),
                      const SizedBox(width: 8),
                      _buildDot(isActive: false),
                      const SizedBox(width: 8),
                      _buildDot(isActive: false),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Tombol Lanjut ke Login
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD94A6A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Lanjutkan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk titik indikator slider
  Widget _buildDot({required bool isActive}) {
    return Container(
      width: isActive ? 10 : 8,
      height: isActive ? 10 : 8,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFD94A6A) : const Color(0xFFE5989B),
        shape: BoxShape.circle,
      ),
    );
  }
}

// ─── CUSTOM PAINTER UNTUK EFEK LELEHAN ATAS ───
class _DripPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD6E0).withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.lineTo(0, size.height * 0.5);

    path.cubicTo(
      size.width * 0.1, size.height * 0.9,
      size.width * 0.25, size.height * 0.3,
      size.width * 0.4, size.height * 0.7,
    );
    path.cubicTo(
      size.width * 0.55, size.height * 1.1,
      size.width * 0.7, size.height * 0.4,
      size.width * 0.85, size.height * 0.8,
    );
    path.cubicTo(
      size.width * 0.95, size.height * 0.9,
      size.width, size.height * 0.5,
      size.width, size.height * 0.5,
    );

    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}