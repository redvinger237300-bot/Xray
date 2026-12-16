import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../widgets/glass_button.dart';
import 'crash_screen.dart';
import 'sender_screen.dart';
import 'user_management_screen.dart';
import 'dev_panel_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    final role = auth.role;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Itachi
          Opacity(
            opacity: 0.18,
            child: Image.asset('assets/images/itachi_bg.png', fit: BoxFit.cover),
          ),
          // Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xBB0A0A0A), Color(0xEE0A0A0A), Color(0xFF0A0A0A)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?['username']?.toString().toUpperCase() ?? '-',
                            style: const TextStyle(
                              fontFamily: 'Orbitron',
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: const Color(0x44CC0000),
                              border: Border.all(color: const Color(0x88CC0000)),
                            ),
                            child: Text(
                              role.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFCC0000),
                                fontSize: 10,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white38),
                        onPressed: () async {
                          await auth.logout();
                          if (mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(color: Color(0x44CC0000)),
                  const SizedBox(height: 20),
                  // Menu utama
                  Expanded(
                    child: ListView(
                      children: [
                        const Text(
                          'MENU UTAMA',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Crash tool - semua role bisa akses
                        _MenuCard(
                          icon: Icons.flash_on,
                          title: 'CRASH TOOL',
                          subtitle: 'Kirim payload crash ke target',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CrashScreen()),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Sender management
                        _MenuCard(
                          icon: Icons.send,
                          title: 'SENDER',
                          subtitle: 'Kelola sender kamu',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SenderScreen()),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // User management - Owner, Admin, Reseller, Dev
                        if (['dev', 'owner', 'admin', 'reseller'].contains(role))
                          _MenuCard(
                            icon: Icons.group,
                            title: 'USER MANAGEMENT',
                            subtitle: 'Buat & kelola user',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const UserManagementScreen()),
                            ),
                          ),
                        if (['dev', 'owner', 'admin', 'reseller'].contains(role))
                          const SizedBox(height: 12),
                        // Dev panel - hanya Dev
                        if (role == 'dev')
                          _MenuCard(
                            icon: Icons.developer_mode,
                            title: 'DEV PANEL',
                            subtitle: 'Kontrol penuh server & app',
                            color: const Color(0xFF8B0000),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DevPanelScreen()),
                            ),
                          ),
                      ],
                    ),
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

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0x1AFFFFFF),
          border: Border.all(color: color?.withOpacity(0.4) ?? const Color(0x44CC0000)),
          boxShadow: [
            BoxShadow(
              color: (color ?? const Color(0xFFCC0000)).withOpacity(0.1),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: (color ?? const Color(0xFFCC0000)).withOpacity(0.15),
              ),
              child: Icon(icon, color: color ?? const Color(0xFFCC0000), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}
