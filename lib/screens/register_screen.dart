import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_widgets.dart';
import 'package:provider/provider.dart';
import '../providers/app_providers.dart';
import 'package:intl/intl.dart';

// ─── 04_Register ──────────────────────────────────────────────────────────────
// Figma:
//   - Header gradient #7b6cf6 → #a98cf9, tinggi 220px (lebih pendek dari Login)
//   - Wave putih di y=170
//   - Judul "Buat Akun Bunda" + subtitle "Mulailah perjalanan kehamilan Bunda"
//   - Field: Nama Lengkap, Alamat Email, Password, HPHT (date picker)
//   - Tombol "Buat Akun" (pill ungu + shadow)
//   - Footer "Sudah mempunyai akun? Masuk"
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  DateTime? _hpht;
  bool _isLoading     = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime.now(),
      helpText: 'Pilih HPHT (Hari Pertama Haid Terakhir)',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _hpht = picked);
  }

  String get _hphtDisplay {
    if (_hpht == null) return 'Pilih tanggal HPHT';
    final d = _hpht!;
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

Future<void> _register() async {
    if (_nameCtrl.text.trim().isEmpty || _hpht == null) return;
    
    // Format HPHT ke YYYY-MM-DD untuk MySQL
    String formattedHpht = DateFormat('yyyy-MM-dd').format(_hpht!);

    final success = await context.read<UserProvider>().register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passCtrl.text,
      formattedHpht
    );

    if (success && mounted) {
      context.read<ReminderProvider>().fetchReminders(); 
      Navigator.pushReplacementNamed(context, '/home');
    }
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
            // ── Header Wave (Figma: h=220, lebih pendek dari Login) ───
            _RegisterHeader(),

            // ── Form Area ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 0, 36, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Field Nama Lengkap (Figma: hint "e.g. Siti Rahayu")
                  AuthTextField(
                    label: 'Nama Lengkap',
                    hint: 'e.g. Siti Rahayu',
                    keyboardType: TextInputType.name,
                    controller: _nameCtrl,
                  ),

                  const SizedBox(height: 16),

                  // Field Email (Figma: hint "hello@momaid.com")
                  AuthTextField(
                    label: 'Alamat Email',
                    hint: 'hello@momaid.com',
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailCtrl,
                  ),

                  const SizedBox(height: 16),

                  // Field Password (Figma: hint "Min 8 characters")
                  AuthTextField(
                    label: 'Password',
                    hint: 'Min 8 characters',
                    isPassword: true,
                    controller: _passCtrl,
                  ),

                  const SizedBox(height: 16),

                  // Field HPHT — date picker (Figma: field kosong, label "HPHT")
                  _HphtField(
                    label: _hphtDisplay,
                    hasValue: _hpht != null,
                    onTap: _pickDate,
                  ),

                  const SizedBox(height: 32),

                  // Tombol "Buat Akun" (Figma: btn/Create Account)
                  PrimaryButton(
                    label: 'Buat Akun',
                    onPressed: _register,
                    isLoading: _isLoading,
                  ),

                  const SizedBox(height: 20),

                  // Footer "Sudah mempunyai akun? Masuk"
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah mempunyai akun? ',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Masuk',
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

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header Wave Register ─────────────────────────────────────────────────────
// Figma: lebih pendek (220px) dibanding Login (280px)
class _RegisterHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 220 + topPad,
      child: Stack(
        children: [
          // Gradient background
          Container(
            height: 220 + topPad,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7B6CF6), Color(0xFFA98CF9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Wave putih (Figma: h=160, di y=170)
          Positioned(
            bottom: -30,
            left: -55,
            right: -55,
            child: Container(
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(
                  Radius.elliptical(280, 44),
                ),
              ),
            ),
          ),
          // Back button
          Positioned(
            top: topPad + 12,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          // Teks header
          Positioned(
            top: topPad + 40,
            left: 36,
            right: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buat Akun Bunda',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mulailah perjalanan kehamilan Bunda',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: Colors.white.withOpacity(0.85),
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

// ─── HPHT Field (date picker trigger) ────────────────────────────────────────
// Figma: field biasa tapi isinya tanggal, tap buka DatePicker
class _HphtField extends StatelessWidget {
  const _HphtField({
    required this.label,
    required this.hasValue,
    required this.onTap,
  });
  final String label;
  final bool hasValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HPHT',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textLabel,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 52,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.fieldBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: hasValue
                          ? AppColors.textDark
                          : AppColors.textPlaceholder,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: hasValue ? AppColors.primary : AppColors.textPlaceholder,
                ),
              ],
            ),
          ),
        ),
        if (!hasValue) ...[
          const SizedBox(height: 4),
          const Text(
            'Hari Pertama Haid Terakhir',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: AppColors.textPlaceholder,
            ),
          ),
        ],
      ],
    );
  }
}
