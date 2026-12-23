import 'package:flutter/material.dart';
import 'data/app_store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/cattle_screen.dart';
import 'screens/finance_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';

const kBgImageUrl =
    'https://png.pngtree.com/png-clipart/20240909/original/pngtree-ceramic-tile-cartoon-as-the-dairy-farmer-png-image_15977700.png';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStore.instance.init();
  runApp(const SapiBaruApp());
}

class SapiBaruApp extends StatelessWidget {
  const SapiBaruApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2E7D5B);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      surface: const Color(0xFF121212),
    );
    return MaterialApp(
      title: 'Usaha Sapi Baru',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xE6121212),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardColor: const Color(0xFF1E1E1E),
        dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF1E1E1E)),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xFF1A1A1A),
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1C1C1C),
          labelStyle: const TextStyle(color: Color(0xFFB0BDB6)),
          hintStyle: const TextStyle(color: Color(0xFF8A9690)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF3A3A3A))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF3A3A3A))),
        ),
      ),
      home: AnimatedBuilder(
        animation: AppStore.instance,
        builder: (context, _) => AppStore.instance.isLoggedIn
            ? const HomeShell()
            : const LoginScreen(bgImageUrl: kBgImageUrl),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    DashboardScreen(),
    CattleScreen(),
    FinanceScreen(),
    ProfileScreen(),
  ];

  static const _titles = ['Beranda', 'Data Sapi', 'Keuangan', 'Profil'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index], style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            kBgImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: const Color(0xFF121212)),
          ),
          Container(color: Colors.black.withValues(alpha: 0.72)),
          _pages[_index],
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xF21A1A1A),
        indicatorColor: const Color(0xFF2E7D5B),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.pets_outlined), selectedIcon: Icon(Icons.pets), label: 'Sapi'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'Keuangan'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
