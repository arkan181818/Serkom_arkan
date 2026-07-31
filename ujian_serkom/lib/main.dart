import 'package:flutter/material.dart';
import 'providers/bag_shop_provider.dart';
import 'screens/splash_screen.dart'; // Halaman pertama yang baru saja kita buat
import 'screens/main_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Coba auto-login dari sesi tersimpan
  await AuthService.instance.tryAutoLogin();

  runApp(const BagShopApp());
}

class BagShopApp extends StatefulWidget {
  const BagShopApp({super.key});

  @override
  State<BagShopApp> createState() => _BagShopAppState();
}

class _BagShopAppState extends State<BagShopApp> {
  final AuthService _auth = AuthService.instance;
  late final BagShopProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = BagShopProvider();
    _auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() => setState(() {});

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, child) {
        return MaterialApp(
          title: 'BagStore - Toko Tas',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFD94A6A),
              primary: const Color(0xFFD94A6A),
              secondary: const Color(0xFF0F172A),
              surface: const Color(0xFFFFF0F3),
            ),
            scaffoldBackgroundColor: const Color(0xFFFFF0F3),
            appBarTheme: const AppBarTheme(elevation: 0, centerTitle: false),
            fontFamily: 'Roboto',
          ),
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    // 1. Belum login → Tampilkan SplashScreen (halaman lelehan pink pertama)
    if (!_auth.isLoggedIn) {
      return const SplashScreen();
    }

    // 2. Sudah login tapi app masih loading data/provider
    if (_provider.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF0F3),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFD94A6A),
          ),
        ),
      );
    }

    // 3. Sudah login & siap → Tampilkan MainScreen (yang berisi HomeCatalogScreen)
    return MainScreen(
      provider: _provider,
      authService: _auth,
    );
  }
}