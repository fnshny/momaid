import 'package:flutter/material.dart';
import 'package:tubes_pab/providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_widgets.dart';
// import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
// ─── 03_Login ─────────────────────────────────────────────────────────────────
// Figma:
//   - Header gradient #7b6cf6 → #a98cf9, tinggi 280px
//   - Wave ellipse putih di y=200 (melengkung ke bawah)
//   - Judul "Hallo Bunda" + subtitle
//   - Field: Alamat Email, Password
//   - Link "Forgot password?" kanan bawah field
//   - Tombol "Masuk" (pill ungu + shadow)
//   - Divider "— or continue with —"
//   - Tombol "Lanjut Dengan Google" (border outline + logo Google)
//   - Footer "Belum Punya Akun? Daftar"
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

Future<void> _login() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) return;
    final success = await context.read<UserProvider>().login(
      _emailCtrl.text.trim(), 
      _passCtrl.text
    );
    if (success && mounted) {
      // Ingat untuk fetch reminders juga!
      context.read<ReminderProvider>().fetchReminders(); 
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login Gagal. Cek email & password.')),
      );
    }
  }

  Future<void> _loginGoogle() async {
    final status = await context.read<UserProvider>().loginWithGoogle();
    if (!mounted) return;

    if (status == 'success') {
      context.read<ReminderProvider>().fetchReminders();
      Navigator.pushReplacementNamed(context, '/home');
    } else if (status == 'need_hpht') {
      _showHphtDialog();
    } else if (status == 'error') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login Google gagal atau dibatalkan.')),
      );
    }
  }

  void _showHphtDialog() {
    DateTime? selectedDate;
    bool dialogLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Halo Bunda ${context.read<UserProvider>().tempGoogleName}!',
                style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Mohon pilih tanggal Hari Pertama Haid Terakhir (HPHT) untuk menghitung usia kehamilan.',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2023),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE0E0E5)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate == null 
                              ? 'Pilih Tanggal HPHT' 
                              : '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: selectedDate == null ? AppColors.textPlaceholder : const Color(0xFF33334D),
                              fontSize: 14,
                            ),
                          ),
                          const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                if (dialogLoading)
                  const CircularProgressIndicator()
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (selectedDate == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pilih tanggal HPHT terlebih dahulu.')),
                        );
                        return;
                      }
                      setDialogState(() => dialogLoading = true);
                      
                      final dateStr = '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}';
                      final success = await context.read<UserProvider>().registerGoogleUser(dateStr);
                      
                      if (!ctx.mounted) return;
                      if (success) {
                        context.read<ReminderProvider>().fetchReminders();
                        Navigator.pop(ctx);
                        Navigator.pushReplacementNamed(context, '/home');
                      } else {
                        setDialogState(() => dialogLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Gagal menyimpan profil.')),
                        );
                      }
                    },
                    child: const Text('Lanjut'),
                  ),
                ]
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Wave (Figma: h=280, wave di y=200) ────────────
            _LoginHeader(),

            // ── Form area ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 0, 36, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Field Email (Figma: label "Alamat Email", hint "hello@momaid.com")
                  AuthTextField(
                    label: 'Alamat Email',
                    hint: 'hello@momaid.com',
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailCtrl,
                  ),

                  const SizedBox(height: 16),

                  // Field Password (Figma: label "Password", hint "Enter your password")
                  AuthTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    isPassword: true,
                    controller: _passCtrl,
                  ),

                  // Link Forgot Password (Figma: kanan, warna #7b6cf6)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        // TODO: navigasi ke ForgotPasswordScreen
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 0, vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Tombol Masuk (Figma: btn/Sign In, rounded-28, shadow ungu)
                  PrimaryButton(
                    label: 'Masuk',
                    onPressed: _login,
                    isLoading: _isLoading,
                  ),

                  const SizedBox(height: 28),

                  // Divider "— or continue with —" (Figma: warna #a6a6bf)
                  Row(
                    children: [
                      const Expanded(child: Divider(color: Color(0xFFE0E0E5))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or continue with',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: AppColors.textPlaceholder,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: Color(0xFFE0E0E5))),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Tombol Google (Figma: border outline + logo + teks)
                  _GoogleButton(onPressed: _loginGoogle),

                  const SizedBox(height: 28),

                  // Footer "Belum Punya Akun? Daftar"
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Belum Punya Akun? ',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: const Text(
                          'Daftar',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header Wave Login ────────────────────────────────────────────────────────
// Figma: gradient 280px tinggi, ellipse melengkung putih di bawahnya
class _LoginHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 280 + topPad,
      child: Stack(
        children: [
          // Gradient background (Figma: #7b6cf6 → #a98cf9)
          Container(
            height: 280 + topPad,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7B6CF6), Color(0xFFA98CF9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Wave putih melengkung (Figma: Ellipse h=200, w=500, di y=200)
          Positioned(
            bottom: -30,
            left: -55,
            right: -55,
            child: Container(
              height: 90,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(
                  Radius.elliptical(280, 48),
                ),
              ),
            ),
          ),
          // Teks header
          Positioned(
            top: topPad + 60,
            left: 36,
            right: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hallo Bunda 👋',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Masuk untuk melanjutkan perjalanan\nkehamilan Bunda.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: Colors.white.withOpacity(0.85),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tombol Google ────────────────────────────────────────────────────────────
// Figma: border outline #e0e0e5, logo Google + teks "Lanjut Dengan Google"
class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE0E0E5), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          backgroundColor: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TODO: ganti dengan Image.asset('assets/images/google_logo.png', width: 24)
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE0E0E5)),
              ),
              child: const Center(
                child: Text('G',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4285F4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Lanjut Dengan Google',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF33334D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
