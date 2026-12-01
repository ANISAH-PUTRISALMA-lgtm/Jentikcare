import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'repository/pengaturan_repository.dart';
import 'views/dashboard_page.dart';
import 'views/form_page.dart';
import 'views/login_page.dart';
import 'models/pemeriksaan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // sqflite memakai driver berbeda untuk web dan desktop.
  // Android/iOS menggunakan implementasi sqflite bawaan platform.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final pengaturan = PengaturanRepository();
  final temaGelapAwal = await pengaturan.ambilTemaGelap();
  runApp(JentikCareApp(isDarkMode: temaGelapAwal));
}

class JentikCareApp extends StatefulWidget {
  const JentikCareApp({super.key, required this.isDarkMode});

  final bool isDarkMode;

  @override
  State<JentikCareApp> createState() => _JentikCareAppState();
}

class _JentikCareAppState extends State<JentikCareApp> {
  final PengaturanRepository _pengaturan = PengaturanRepository();
  late bool _darkTheme = widget.isDarkMode;

  Future<void> _ubahTema(bool statusGelap) async {
    await _pengaturan.simpanTemaGelap(statusGelap);
    if (!mounted) return;
    setState(() => _darkTheme = statusGelap);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JentikCare - Pemantauan Jentik',
      debugShowCheckedModeBanner: false,
      themeMode: _darkTheme ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0D6655),
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF0D6655),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/dashboard': (context) => DashboardPage(
              gelap: _darkTheme,
              onGelapChanged: _ubahTema,
            ),
        // Named route JS 6. Argument Pemeriksaan? dipakai untuk mode edit;
        // null berarti form tambah data baru.
        '/form': (context) {
          final awal = ModalRoute.of(context)?.settings.arguments;
          return FormPage(awal: awal is Pemeriksaan ? awal : null);
        },
      },
    );
  }
}
