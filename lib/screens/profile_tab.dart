import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import '../theme/app_colors.dart';
import '../providers/app_providers.dart'; // Import Provider

// ─── 10_Profile Tab ───────────────────────────────────────────────────────────
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  static const _menuItems = [
    _MenuItemData(
      icon: Icons.person_outline_rounded,
      title: 'Edit Profile',
      subtitle: 'Name, photo, due date',
    ),
    _MenuItemData(
      icon: Icons.notifications_none_rounded,
      title: 'Notifications',
      subtitle: 'Reminder preferences',
    ),
    _MenuItemData(
      icon: Icons.people_outline_rounded,
      title: 'Family Access',
      subtitle: 'Manage shared access',
    ),
    _MenuItemData(
      icon: Icons.shield_outlined,
      title: 'Privacy & Security',
      subtitle: 'Data and permissions',
    ),
    _MenuItemData(
      icon: Icons.assignment_outlined,
      title: 'Health Data',
      subtitle: 'Export & manage records',
    ),
    _MenuItemData(
      icon: Icons.help_outline_rounded,
      title: 'Help & Support',
      subtitle: 'FAQ and contact',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, user, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F6FA),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // ── Header gradient + avatar (Tersinkronisasi) ──────────────
                _ProfileHeader(user: user),

                // ── Stats card (Tersinkronisasi) ────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                  child: Transform.translate(
                    offset: const Offset(0, -40),
                    child: _StatsCard(user: user),
                  ),
                ),

                // ── Section label "Settings" ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Transform.translate(
                    offset: const Offset(0, -24),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Menu items ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                  child: Transform.translate(
                    offset: const Offset(0, -24),
                    child: Column(
                      children: _menuItems.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _MenuItem(data: item),
                      )).toList(),
                    ),
                  ),
                ),

                // ── Tombol Sign Out ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(36, 8, 36, 40),
                  child: _SignOutButton(
                    onPressed: () => _confirmSignOut(context, user),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmSignOut(BuildContext context, UserProvider user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sign Out?',
          style: TextStyle(
            fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        content: const Text(
          'Yakin ingin keluar dari akun Momaid?',
          style: TextStyle(
            fontFamily: 'Inter', fontSize: 14, color: Color(0xFF8C8CA6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(
                fontFamily: 'Inter', color: Color(0xFF8C8CA6), fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await user.logout(); // Memanggil fungsi P3 Hapus Sesi
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text(
              'Sign Out',
              style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header Tersinkronisasi ──────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});
  final UserProvider user;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      height: 280 + topPad,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7B6CF6), Color(0xFFF9A8C9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: topPad + 16),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.25),
                ),
              ),
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.35),
                ),
                child: Center(
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      fontFamily: 'Inter', fontSize: 32, fontWeight: FontWeight.w700,
                      color: Color(0xFF7B6CF6),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            user.name.isEmpty ? 'Memuat...' : user.name,
            style: const TextStyle(
              fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            user.hpht.isEmpty ? 'HPHT: -' : 'HPHT: ${user.hpht}',
            style: TextStyle(
              fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w400,
              color: Colors.white.withOpacity(0.80),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─── Stats Card Tersinkronisasi ─────────────────────────────────────────────
class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.user});
  final UserProvider user;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF331A66).withOpacity(0.08),
            blurRadius: 16, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _StatItem(value: '${user.weekPregnancy}', label: 'Minggu'),
          _statDivider(),
          _StatItem(value: '${user.daysLeft}', label: 'Hari Lagi'),
          _statDivider(),
          _StatItem(value: '${user.totalVisits}', label: 'Kunjungan'),
        ],
      ),
    );
  }

  Widget _statDivider() => Container(width: 1, height: 40, color: const Color(0xFFE5E5F2));
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w700,
              color: Color(0xFF7B6CF6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w400,
              color: Color(0xFF8C8CA6),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Menu Item & SignOut Button Tetap Sama ──────────────────────────────────
class _MenuItemData {
  final IconData icon;
  final String title;
  final String subtitle;

  const _MenuItemData({
    required this.icon, required this.title, required this.subtitle,
  });
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.data});
  final _MenuItemData data;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF331A66).withOpacity(0.08),
              blurRadius: 16, offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(data.icon, size: 22, color: const Color(0xFF4D4D73)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(
                      fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w400,
                      color: Color(0xFF8C8CA6),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFFB2B2CC)),
          ],
        ),
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFFFF0F0),
          side: const BorderSide(color: Color(0xFFFF6B6B), width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
        ),
        child: const Text(
          'Sign Out',
          style: TextStyle(
            fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600,
            color: Color(0xFFFF6B6B),
          ),
        ),
      ),
    );
  }
}