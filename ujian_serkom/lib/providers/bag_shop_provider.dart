import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/category.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';
import '../config/api_config.dart';

class BagShopProvider extends ChangeNotifier {
  final List<Product> _products = [];
  final List<CategoryModel> _categories = [];
  final List<CartItem> _cart = [];
  final List<OrderModel> _orders = [];
  
  bool _isLoading = false;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  final String baseUrl = ApiConfig.baseUrl;

  List<Product> get products {
    return _products.where((p) {
      final matchesCategory = _selectedCategory == 'Semua' || p.category == _selectedCategory;
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Product> get allProducts => List.unmodifiable(_products);
  List<CategoryModel> get categories {
    return [
      CategoryModel(id: 'all', name: 'Semua', icon: Icons.category),
      ..._categories,
    ];
  }
  List<CartItem> get cart => List.unmodifiable(_cart);
  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);

  double get cartSubtotal => _cart.fold(0.0, (sum, item) => sum + item.totalPrice);

  BagShopProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load Categories
      final catRes = await http.get(Uri.parse('$baseUrl/categories'));
      if (catRes.statusCode == 200) {
        _categories.clear();
        final List catData = jsonDecode(catRes.body);
        for (var c in catData) {
          _categories.add(CategoryModel(
            id: c['id'].toString(),
            name: c['name'],
            icon: Icons.shopping_bag_outlined, // Simplified icon parsing
          ));
        }
      }

      // Load Products
      final prodRes = await http.get(Uri.parse('$baseUrl/products'));
      if (prodRes.statusCode == 200) {
        _products.clear();
        final List prodData = jsonDecode(prodRes.body);
        for (var p in prodData) {
          _products.add(Product(
            id: p['id'].toString(),
            name: p['name'],
            description: p['description'],
            price: double.parse(p['price'].toString()),
            category: p['category'],
            imageUrl: p['image_url'],
            rating: double.parse(p['rating'].toString()),
          ));
        }
      }
    } catch (e) {
      print('Error loading data: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectCategory(String categoryName) {
    _selectedCategory = categoryName;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // --- KATEGORI MANAGEMENT (ADMIN) ---
  Future<void> addCategory(String name, IconData icon) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/categories'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'icon': 'shopping_bag_outlined'}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _categories.add(CategoryModel(
          id: data['id'].toString(),
          name: data['name'],
          icon: icon,
        ));
        notifyListeners();
      }
    } catch (e) {
      print('Failed to add category: $e');
    }
  }

  void deleteCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // --- PRODUK MANAGEMENT (ADMIN) ---
  Future<void> addProduct({
    required String name,
    required String description,
    required double price,
    required String category,
    required String imageUrl,
    double rating = 5.0,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'description': description,
          'price': price,
          'category': category,
          'imageUrl': imageUrl,
          'rating': rating,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _products.insert(0, Product(
          id: data['id'].toString(),
          name: data['name'],
          description: data['description'],
          price: double.parse(data['price'].toString()),
          category: data['category'],
          imageUrl: data['image_url'],
          rating: double.parse(data['rating'].toString()),
        ));
        notifyListeners();
      }
    } catch (e) {
      print('Failed to add product: $e');
    }
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    _cart.removeWhere((item) => item.product.id == id);
    notifyListeners();
  }

  // --- KERANJANG MANAGEMENT ---
  void addToCart(Product product, {int quantity = 1, String size = '18 cm'}) {
    final existingIndex = _cart.indexWhere(
      (item) => item.product.id == product.id && item.selectedSize == size,
    );

    if (existingIndex >= 0) {
      _cart[existingIndex].quantity += quantity;
    } else {
      _cart.add(CartItem(product: product, quantity: quantity, selectedSize: size));
    }
    notifyListeners();
  }

  void updateQuantity(CartItem item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) {
      _cart.remove(item);
    }
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    _cart.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // --- ORDER MANAGEMENT ---
  OrderModel? placeOrder({
    required String address,
    required String shippingMethod,
    required String paymentMethod,
    required double shippingFee,
  }) {
    if (_cart.isEmpty) return null;

    final newOrder = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: List.from(_cart),
      totalAmount: cartSubtotal + shippingFee,
      shippingFee: shippingFee,
      shippingAddress: address,
      shippingMethod: shippingMethod,
      paymentMethod: paymentMethod,
      date: DateTime.now(),
      status: 'Dikemas',
    );

    _orders.insert(0, newOrder);
    _cart.clear();
    notifyListeners();
    return newOrder;
  }
}