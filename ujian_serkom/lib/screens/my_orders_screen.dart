import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/bag_shop_provider.dart';
import '../models/order_model.dart';

class MyOrdersScreen extends StatelessWidget {
  final BagShopProvider provider;
  final VoidCallback? onBackToHome;

  const MyOrdersScreen({
    super.key,
    required this.provider,
    this.onBackToHome,
  });

  String _formatCurrency(double price) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(price);
  }

  Widget _buildOrderList(List<OrderModel> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('Belum ada pesanan', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (ctx, idx) {
        final order = orders[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.id,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD94A6A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.status,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD94A6A),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Column(
                  children: order.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Text('${item.quantity}x ', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Expanded(child: Text(item.product.name)),
                          Text(_formatCurrency(item.totalPrice)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('dd MMM yyyy, HH:mm').format(order.date),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      'Total: ${_formatCurrency(order.totalAmount)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD94A6A),
                        fontSize: 14,
                      ),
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

  @override
  Widget build(BuildContext context) {
    final allOrders = provider.orders;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          leading: onBackToHome != null
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBackToHome,
                )
              : (Navigator.canPop(context) ? const BackButton() : null),
          title: const Text('Pesanan Saya', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0,
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Color(0xFFD94A6A),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFFD94A6A),
            tabs: [
              Tab(text: 'Belum Bayar'),
              Tab(text: 'Dikemas'),
              Tab(text: 'Dikirim'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList(allOrders.where((o) => o.status == 'Belum Bayar').toList()),
            _buildOrderList(allOrders.where((o) => o.status == 'Dikemas').toList()),
            _buildOrderList(allOrders.where((o) => o.status == 'Dikirim').toList()),
            _buildOrderList(allOrders.where((o) => o.status == 'Selesai').toList()),
          ],
        ),
      ),
    );
  }
}
