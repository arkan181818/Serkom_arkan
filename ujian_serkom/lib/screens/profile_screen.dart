import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../providers/bag_shop_provider.dart';
import 'admin_panel_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AuthService authService;
  final BagShopProvider provider;

  const ProfileScreen({
    super.key,
    required this.authService,
    required this.provider,
  });

  void _logout(BuildContext context) {
    authService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;
    final isAdmin = authService.isAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Foto Profil (Placeholder)
            CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFFD94A6A).withOpacity(0.1),
              child: const Icon(
                Icons.person_rounded,
                size: 50,
                color: Color(0xFFD94A6A),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.name ?? 'Pengguna',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? 'email@example.com',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isAdmin ? const Color(0xFFD94A6A) : Colors.blueGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isAdmin ? 'Administrator' : 'Customer',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),

            // Menu List
            if (isAdmin)
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Color(0xFFD94A6A)),
                title: const Text('Admin Panel'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => AdminPanelScreen(provider: provider),
                    ),
                  );
                },
              ),
            if (isAdmin)
              const Divider(),

            ListTile(
              leading: const Icon(Icons.help_outline_rounded, color: Colors.grey),
              title: const Text('Pusat Bantuan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: Colors.grey),
              title: const Text('Tentang Aplikasi'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text('Keluar (Logout)', style: TextStyle(color: Colors.red)),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }
}
