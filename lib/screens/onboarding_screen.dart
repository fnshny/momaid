import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_widgets.dart';

// ─── Data 3 halaman Onboarding dari Figma ────────────────────────────────────
// Frame 02_Onboarding  : "Pendamping Kehamilan Anda"
// Frame 02_Onboarding2 : "Asisten untuk pengingat obat"
// Frame 02_Onboarding3 : "Pantau perkembangan buah hati"
class _OnboardingData {
  final String title;
  final String description;
  // TODO: ganti iconPath dengan Image.asset saat asset ibu hamil ditambahkan
  final IconData icon;
  final Color iconColor;

  const _OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
  });
}

const _pages = [
  _OnboardingData(
    title: 'Pendamping\nKehamilan Anda',
    description:
      'Pantau setiap keadaan, tetap terorganisir, dan rasakan dukungan sepanjang perjalanan kehamilan Anda yang indah.',
    icon: Icons.favorite_rounded,
    iconColor: Color(0xFFFF8FAB),
  ),
  _OnboardingData(
    title: 'Asisten untuk\nPengingat Obat',
    description:
      'Pengingat bila lupa meminum obat dengan notifikasi dan alarm yang tepat.',
    icon: Icons.medication_rounded,
    iconColor: Color(0xFF7B6CF6),
  ),
  _OnboardingData(
    title: 'Pantau Perkembangan\nBuah Hati',
    description:
      'Lihat perkembangan si kecil dengan melihat jadwal pemeriksaan bersama dokter.',
    icon: Icons.child_care_rounded,
    iconColor: Color(0xFF6ECFB3),
  ),
];

// ─── 02_Onboarding Screen ─────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_current < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      // Halaman terakhir → ke Login
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _goToLogin() => Navigator.pushReplacementNamed(context, '/login');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.onboardingBg,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => _OnboardingPage(data: _pages[i]),
          ),

          // Dot indicator + tombol — fixed di bawah (Figma: y=430, y=700, y=768)
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(36, 0, 36, 48),
              // Gradient samar agar teks di atas konten tetap terbaca
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.onboardingBg.withOpacity(0),
                    AppColors.onboardingBg,
                    AppColors.onboardingBg,
                  ],
                  stops: const [0, 0.15, 1],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dot indicator (Figma: titik aktif lebih lebar)
                  DotIndicator(count: _pages.length, current: _current),

                  const SizedBox(height: 36),

                  // Judul & deskripsi (Figma: left=36, w=318)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _pages[_current].title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _pages[_current].description,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        color: AppColors.textMuted,
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Tombol "Ayo Mulai" (Figma: btn/Get Started, h=56, rounded-28)
                  PrimaryButton(
                    label: _current == _pages.length - 1 ? 'Mulai Sekarang' : 'Ayo Mulai',
                    onPressed: _next,
                  ),

                  const SizedBox(height: 12),

                  // Tombol "Aku sudah mempunyai akun" (Figma: btn/I already have an account)
                  OutlineButton(
                    label: 'Aku sudah mempunyai akun',
                    onPressed: _goToLogin,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Single Onboarding Page ───────────────────────────────────────────────────
// Figma: ellipse besar kiri atas (480x480, ungu muda) + ilustrasi ibu hamil
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});
  final _OnboardingData data;

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // Ellipse besar kiri atas (Figma: left=-45, top=-80, size=480)
        Positioned(
          left: -45, top: -80,
          child: Container(
            width: 480, height: 480,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(0.08),
            ),
          ),
        ),

        // Area ilustrasi tengah-atas (Figma: lingkaran ilustrasi ibu hamil ~130x130)
        Positioned(
          top: screenH * 0.08,
          left: 0, right: 0,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Lingkaran latar (Figma: Ellipse 160x160, lalu 100x100)
                Container(
                  width: 160, height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withOpacity(0.10),
                  ),
                ),
                Container(
                  width: 130, height: 160,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(65),
                    color: AppColors.primary.withOpacity(0.08),
                  ),
                ),
                // Ikon placeholder
                // TODO: ganti dengan Image.asset('assets/images/pregnant.png', width: 130, height: 130)
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.12),
                        blurRadius: 20, offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(data.icon, color: data.iconColor, size: 48),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
