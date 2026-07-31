import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/bag_shop_provider.dart';
import '../services/auth_service.dart';
import 'my_orders_screen.dart';

class CartCheckoutScreen extends StatefulWidget {
  final BagShopProvider provider;

  const CartCheckoutScreen({super.key, required this.provider});

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  int _currentStep = 0; // 0 = Keranjang Belanja (Screen 7), 1 = Checkout (Screen 8)

  // Options Checkout
  String _shippingMethod = 'Regular (2-3 hari)';
  double _shippingFee = 15000;
  String _paymentMethod = 'Transfer Bank';
  late final TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final userName = AuthService.instance.currentUser?.name ?? 'Nama Pengguna';
    _addressCtrl = TextEditingController(
      text: '$userName | 0812-3456-7890\nJl. Merdeka No. 123, Kec. Sukajadi, Kota Bandung, Jawa Barat 40161',
    );
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  String _formatCurrency(double price) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(price);
  }

  void _handlePlaceOrder() {
    final order = widget.provider.placeOrder(
      address: _addressCtrl.text,
      shippingMethod: _shippingMethod,
      paymentMethod: _paymentMethod,
      shippingFee: _shippingFee,
    );

    if (order != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Column(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green, size: 60),
              SizedBox(height: 10),
              Text('Pesanan Berhasil!', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Nomor Pesanan: ${order.id}\nTerima kasih telah berbelanja tas di BagStore! Pesanan Anda sedang diproses.',
            textAlign: TextAlign.center,
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Pop cart screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => MyOrdersScreen(provider: widget.provider),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD94A6A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('LIHAT PESANAN SAYA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.provider.cart;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: _currentStep == 1 ? IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => setState(() => _currentStep = 0),
        ) : null,
        title: Text(
          _currentStep == 0 ? 'Keranjang Belanja' : 'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold, color: _currentStep == 0 ? Colors.white : const Color(0xFF0F172A)),
        ),
        backgroundColor: _currentStep == 0 ? const Color(0xFF0F172A) : Colors.white,
        foregroundColor: _currentStep == 0 ? Colors.white : const Color(0xFF0F172A),
        elevation: _currentStep == 1 ? 0 : 4,
      ),
      body: cart.isEmpty && _currentStep == 0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 90, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('Keranjang belanja Anda kosong', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD94A6A)),
                    child: const Text('Mulai Belanja', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: _currentStep == 0 ? _buildCartView() : _buildCheckoutView(),
                ),
                _buildBottomSummary(),
              ],
            ),
    );
  }

  // --- SCREEN 7: KERANJANG BELANJA ---
  Widget _buildCartView() {
    final cart = widget.provider.cart;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cart.length,
      itemBuilder: (context, index) {
        final item = cart[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    item.product.imageUrl,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      width: 70,
                      height: 70,
                      color: const Color(0xFFFFF0F3),
                      child: const Icon(Icons.shopping_bag, color: Color(0xFFD94A6A)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ukuran: ${item.selectedSize}',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatCurrency(item.product.price),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD94A6A),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Stepper + / - (Matching Screen 7)
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      onPressed: () => widget.provider.updateQuantity(item, -1),
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: () => widget.provider.updateQuantity(item, 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- SCREEN 8: CHECKOUT ---
  Widget _buildCheckoutView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. ALAMAT PENGIRIMAN (Matching Screen 8)
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Alamat Pengiriman',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      TextButton(
                        onPressed: () {
                          // Mocking GPS map feature
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Membuka Google Maps GPS (Fitur mendatang)')),
                          );
                        },
                        child: const Text('Ubah', style: TextStyle(color: Color(0xFFD94A6A))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _addressCtrl.text,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. METODE PENGIRIMAN (Matching Screen 8)
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Metode Pengiriman',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  RadioListTile<String>(
                    title: const Text('Regular (2-3 hari)'),
                    secondary: Text(_formatCurrency(15000), style: const TextStyle(fontWeight: FontWeight.bold)),
                    value: 'Regular (2-3 hari)',
                    groupValue: _shippingMethod,
                    activeColor: const Color(0xFFD94A6A),
                    onChanged: (val) {
                      setState(() {
                        _shippingMethod = val!;
                        _shippingFee = 15000;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Express (1 hari)'),
                    secondary: Text(_formatCurrency(25000), style: const TextStyle(fontWeight: FontWeight.bold)),
                    value: 'Express (1 hari)',
                    groupValue: _shippingMethod,
                    activeColor: const Color(0xFFD94A6A),
                    onChanged: (val) {
                      setState(() {
                        _shippingMethod = val!;
                        _shippingFee = 25000;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. METODE PEMBAYARAN (Matching Screen 8)
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  RadioListTile<String>(
                    title: const Text('Transfer Bank'),
                    value: 'Transfer Bank',
                    groupValue: _paymentMethod,
                    activeColor: const Color(0xFFD94A6A),
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  RadioListTile<String>(
                    title: const Text('COD (Bayar di Tempat)'),
                    value: 'COD (Bayar di Tempat)',
                    groupValue: _paymentMethod,
                    activeColor: const Color(0xFFD94A6A),
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- RINGKASAN BIAYA & BUTTON BOTTOM (Matching Screens 7 & 8) ---
  Widget _buildBottomSummary() {
    final subtotal = widget.provider.cartSubtotal;
    final total = subtotal + (_currentStep == 1 ? _shippingFee : 15000);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal (${widget.provider.cartCount} Produk)', style: const TextStyle(color: Colors.grey)),
              Text(_formatCurrency(subtotal), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ongkir', style: TextStyle(color: Colors.grey)),
              Text(_formatCurrency(_currentStep == 1 ? _shippingFee : 15000), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                _formatCurrency(total),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFD94A6A)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep == 0) {
                  setState(() => _currentStep = 1);
                } else {
                  _handlePlaceOrder();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD94A6A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                _currentStep == 0 ? 'Checkout' : 'Buat Pesanan',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
