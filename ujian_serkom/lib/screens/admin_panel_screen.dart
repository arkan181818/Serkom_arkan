import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/bag_shop_provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AdminPanelScreen extends StatefulWidget {
  final BagShopProvider provider;

  const AdminPanelScreen({super.key, required this.provider});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controllers Kategori
  final _categoryNameCtrl = TextEditingController();

  // Controllers Produk
  final _productNameCtrl = TextEditingController();
  final _productDescCtrl = TextEditingController();
  final _productPriceCtrl = TextEditingController();
  final _productImageCtrl = TextEditingController();
  String? _selectedCategory;

  final List<String> _sampleImageUrls = [
    'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=500&q=80',
    'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=500&q=80',
    'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500&q=80',
    'https://images.unsplash.com/photo-1547949003-9792a18a2601?w=500&q=80',
    'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=500&q=80',
    'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=500&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _categoryNameCtrl.dispose();
    _productNameCtrl.dispose();
    _productDescCtrl.dispose();
    _productPriceCtrl.dispose();
    _productImageCtrl.dispose();
    super.dispose();
  }

  void _handleAddCategory() {
    final name = _categoryNameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama kategori tidak boleh kosong')),
      );
      return;
    }

    widget.provider.addCategory(name, Icons.shopping_bag_outlined);
    _categoryNameCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kategori "$name" berhasil ditambahkan!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _handleAddProduct() {
    final name = _productNameCtrl.text.trim();
    final desc = _productDescCtrl.text.trim();
    final priceStr = _productPriceCtrl.text.trim();
    final imageUrl = _productImageCtrl.text.trim();

    if (name.isEmpty || priceStr.isEmpty || _selectedCategory == null || imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi Nama, Harga, Kategori, dan URL Gambar Produk')),
      );
      return;
    }

    final price = double.tryParse(priceStr) ?? 0;
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga produk tidak valid')),
      );
      return;
    }

    widget.provider.addProduct(
      name: name,
      description: desc.isEmpty ? 'Tas elegan kualitas premium.' : desc,
      price: price,
      category: _selectedCategory!,
      imageUrl: imageUrl,
    );

    _productNameCtrl.clear();
    _productDescCtrl.clear();
    _productPriceCtrl.clear();
    _productImageCtrl.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Produk "$name" berhasil ditambahkan!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _formatCurrency(double price) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(price);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Admin Panel - Toko Tas',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD94A6A),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey.shade400,
          tabs: const [
            Tab(icon: Icon(Icons.category_rounded), text: 'Kelola Kategori'),
            Tab(icon: Icon(Icons.add_shopping_cart_rounded), text: 'Kelola Produk'),
            Tab(icon: Icon(Icons.people_alt_rounded), text: 'Kelola Akun'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryTab(),
          _buildProductTab(),
          _buildUserTab(),
        ],
      ),
    );
  }

  // --- TAB 1: KELOLA KATEGORI ---
  Widget _buildCategoryTab() {
    final categories = widget.provider.categories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CARD FORM TAMBAH KATEGORI
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.add_box_rounded, color: Color(0xFFD94A6A)),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Kategori Baru',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _categoryNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Kategori (Contoh: Shoulder Bag)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.label_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _handleAddCategory,
                      icon: const Icon(Icons.save_rounded, color: Colors.white),
                      label: const Text('Simpan Kategori', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD94A6A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Text(
            'Daftar Kategori Saat Ini',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 10),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFFFE8EC),
                    child: Icon(cat.icon, color: const Color(0xFFD94A6A), size: 20),
                  ),
                  title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: cat.name == 'Semua'
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () {
                            widget.provider.deleteCategory(cat.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Kategori "${cat.name}" dihapus')),
                            );
                          },
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- TAB 2: KELOLA PRODUK ---
  Widget _buildProductTab() {
    final categories = widget.provider.categories.where((c) => c.name != 'Semua').toList();
    final allProducts = widget.provider.allProducts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CARD FORM TAMBAH PRODUK
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.post_add_rounded, color: Color(0xFFD94A6A)),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Produk Tas Baru',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Nama Produk
                  TextField(
                    controller: _productNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Produk Tas',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.shopping_bag_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Dropdown Kategori
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    hint: const Text('Pilih Kategori Tas'),
                    items: categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat.name,
                        child: Text(cat.name),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.category_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Harga
                  TextField(
                    controller: _productPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Harga Produk (Rp)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Deskripsi
                  TextField(
                    controller: _productDescCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi Produk',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.description_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Image URL
                  TextField(
                    controller: _productImageCtrl,
                    decoration: InputDecoration(
                      labelText: 'URL Gambar Produk',
                      hintText: 'Masukkan link gambar (https://...)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _handleAddProduct,
                      icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                      label: const Text('Tambah Produk Ke Katalog', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD94A6A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Daftar Produk Saat Ini (${allProducts.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 10),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allProducts.length,
            itemBuilder: (context, index) {
              final prod = allProducts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      prod.imageUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        width: 48,
                        height: 48,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.shopping_bag, size: 24),
                      ),
                    ),
                  ),
                  title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${prod.category} • ${_formatCurrency(prod.price)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      widget.provider.deleteProduct(prod.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Produk "${prod.name}" dihapus')),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- TAB 3: KELOLA AKUN USER ---
  Widget _buildUserTab() {
    return FutureBuilder<List<UserModel>>(
      future: AuthService.instance.fetchAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFD94A6A)));
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Belum ada data user.'));
        }

        final users = snapshot.data!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar Akun Pengguna (${users.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  final isAdmin = user.isAdmin;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isAdmin ? Colors.amber.shade100 : const Color(0xFFFFE8EC),
                        child: Icon(
                          isAdmin ? Icons.admin_panel_settings : Icons.person,
                          color: isAdmin ? Colors.amber.shade800 : const Color(0xFFD94A6A),
                        ),
                      ),
                      title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(user.email),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isAdmin ? Colors.amber.shade100 : Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isAdmin ? Colors.amber.shade800 : Colors.blue.shade800,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
