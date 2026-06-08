import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/app_providers.dart';

// ─── 01_Splash_Screen ─────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();

    // Auto-navigate setelah 2.5 detik sekaligus CEK SESI LOGIN (P3)
    Future.delayed(const Duration(milliseconds: 2500), () async {
      if (!mounted) return;

      final userProvider = context.read<UserProvider>();
      await userProvider.checkSession();

      if (!mounted) return;

      if (userProvider.isLoggedIn) {
        // Jika sudah login sebelumnya, tarik data pengingat dan langsung ke Home
        context.read<ReminderProvider>().fetchReminders();
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        // Jika belum login, arahkan ke Onboarding
        Navigator.of(context).pushReplacementNamed('/onboarding');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF7B6CF6),
              Color(0xFF9980FA),
              AppColors.splashPink,
            ],
            stops: [0.0, 0.5, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // Dekorasi lingkaran kiri atas
            Positioned(
              left: -80,
              top: -60,
              child: _DecorCircle(size: 300, opacity: 0.15),
            ),
            // Dekorasi lingkaran kanan bawah
            Positioned(
              left: 230,
              top: 580,
              child: _DecorCircle(size: 200, opacity: 0.12),
            ),

            // Konten utama — tengah layar
            Center(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.20),
                        ),
                        child: Center(
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.30),
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 80,
                                height: 80,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Momaid',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Mom Assistant Aid',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ─── ANIMASI LOADING LOTTIE (Pengganti 3 Titik) ───
            Positioned(
              bottom: 40, // Naik sedikit agar tidak terlalu mepet layar bawah
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  height:
                      80, // Sesuaikan ukuran animasi di sini (bisa 60 atau 100)
                  child: Lottie.asset(
                    'assets/lottie/Loading.json', // Pastikan jalur ini sesuai dengan nama filemu
                    fit: BoxFit.contain,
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

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}
