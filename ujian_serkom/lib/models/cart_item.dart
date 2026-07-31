import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  final String selectedSize;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize = 'Standard',
  });

  double get totalPrice => product.price * quantity;
}
