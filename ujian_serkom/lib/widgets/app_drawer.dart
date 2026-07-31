import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../providers/bag_shop_provider.dart';
import '../screens/admin_panel_screen.dart';
import '../screens/cart_checkout_screen.dart';
import '../screens/my_orders_screen.dart';

class AppDrawer extends StatelessWidget {
  final BagShopProvider provider;
  final AuthService authService;

  const AppDrawer({
    super.key,
    required this.provider,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;

    return Drawer(
      child: Container(
        color: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // DRAWER HEADER (Matching Screen 4)
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFFD94A6A),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD94A6A),
                  ),
                ),
              ),
              accountName: Text(
                user?.name ?? 'Budi Santoso',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              accountEmail: Text(
                user?.email ?? 'budi@example.com',
                style: const TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ),

            // NAV MENU ITEMS
            ListTile(
              leading: const Icon(Icons.home_outlined, color: Color(0xFFD94A6A)),
              title: const Text('Beranda'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.grid_view_rounded, color: Color(0xFFD94A6A)),
              title: const Text('Kategori'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Stack(
                children: [
                  const Icon(Icons.shopping_cart_outlined, color: Color(0xFFD94A6A)),
                  if (provider.cartCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
                      ),
                    ),
                ],
              ),
              title: const Text('Keranjang'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => CartCheckoutScreen(provider: provider),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined, color: Color(0xFFD94A6A)),
              title: const Text('Pesanan Saya'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => MyOrdersScreen(provider: provider),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_outline, color: Color(0xFFD94A6A)),
              title: const Text('Wishlist'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fitur Wishlist disimpan di lokal')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: Color(0xFFD94A6A)),
              title: const Text('Alamat Saya'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer_outlined, color: Color(0xFFD94A6A)),
              title: const Text('Promo'),
              onTap: () => Navigator.pop(context),
            ),

            const Divider(),

            // ADMIN PANEL MENU ITEM
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFFD94A6A)),
                title: Text(
                  user?.isAdmin == true ? 'Panel Admin (Aktif)' : 'Buka Admin Panel',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD94A6A)),
                ),
                subtitle: const Text('Tambah Kategori & Produk', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => AdminPanelScreen(provider: provider),
                    ),
                  );
                },
              ),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.grey),
              title: const Text('Tentang Kami'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined, color: Colors.grey),
              title: const Text('Pengaturan'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text('Keluar', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                authService.logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}
