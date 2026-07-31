import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../config/api_config.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();
  AuthService._internal();

  UserModel? _currentUser;
  bool _isLoggedIn = false;
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  UserModel? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  String? get errorMessage => _errorMessage;

  final String baseUrl = ApiConfig.baseUrl;

  Future<void> tryAutoLogin() async {
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password, {String? role}) async {
    _errorMessage = null;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final user = data['user'];
          _currentUser = UserModel(
            id: user['id'].toString(),
            name: user['name'],
            email: user['email'],
            role: user['role'],
          );
          _isLoggedIn = true;
          notifyListeners();
          return true;
        }
      }
      _errorMessage = 'Login gagal. Periksa kembali email dan password.';
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi.';
    }
    notifyListeners();
    return false;
  }

  Future<bool> signInWithEmail({required String email, required String password, String? role}) async {
    return login(email, password, role: role);
  }

  Future<bool> registerWithEmail({required String name, required String email, required String password, String role = 'customer'}) async {
    _errorMessage = null;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final user = data['user'];
          _currentUser = UserModel(
            id: user['id'].toString(),
            name: user['name'],
            email: user['email'],
            role: user['role'],
          );
          _isLoggedIn = true;
          notifyListeners();
          return true;
        }
      }
      _errorMessage = 'Registrasi gagal atau email sudah digunakan.';
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi.';
    }
    notifyListeners();
    return false;
  }

  Future<bool> signInWithGoogle() async {
    return login('google.user@example.com', 'google123', role: 'customer');
  }

  Future<bool> signInDemo({String role = 'customer'}) async {
    if (role == 'admin') {
      return login('admin@bagstore.com', 'admin123', role: 'admin');
    }
    return login('budi@example.com', 'user123', role: 'customer');
  }

  void logout() {
    _currentUser = null;
    _isLoggedIn = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<List<UserModel>> fetchAllUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => UserModel.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching users: $e');
    }
    return [];
  }
}