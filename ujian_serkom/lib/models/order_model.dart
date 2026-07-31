import 'cart_item.dart';

class OrderModel {
  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final double shippingFee;
  final String shippingAddress;
  final String shippingMethod;
  final String paymentMethod;
  final DateTime date;
  final String status;

  OrderModel({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.shippingFee,
    required this.shippingAddress,
    required this.shippingMethod,
    required this.paymentMethod,
    required this.date,
    this.status = 'Diproses',
  });
}
