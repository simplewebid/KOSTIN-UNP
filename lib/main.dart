import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ui/design.dart';
import 'package:provider/provider.dart';

import 'providers/kost_provider.dart';
import 'screens/beranda_screen.dart';
import 'screens/cari_screen.dart';
import 'screens/favorit_screen.dart';
import 'screens/tentang_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Design.paper,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const KostinApp());
}

class KostinApp extends StatelessWidget {
  const KostinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KostProvider()),
      ],
      child: MaterialApp(
        title: 'Kost.in UNP',
        debugShowCheckedModeBanner: false,
        theme: Design.theme,
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _screens = [
    BerandaScreen(),
    CariScreen(),
    FavoritScreen(),
    TentangScreen(),
  ];

  static const _navItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home_rounded),
      label: 'Beranda',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.search_rounded),
      label: 'Cari',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.favorite_border),
      activeIcon: Icon(Icons.favorite_rounded),
      label: 'Favorit',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.info_outline),
      activeIcon: Icon(Icons.info_rounded),
      label: 'Tentang',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return DecoratedBox(
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Design.line))),
        child: BottomNavigationBar(
            elevation: 0,
            currentIndex: _currentIndex,
            onTap: (i) {
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() => _currentIndex = i);
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: Design.green,
            unselectedItemColor: Design.muted,
            selectedFontSize: 12,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            unselectedFontSize: 12,
            items: _navItems));
  }
}
