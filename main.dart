import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientasi portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Status bar transparan
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const CrassApp(),
    ),
  );
}

class CrassApp extends StatelessWidget {
  const CrassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crass Project',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A), // hitam pekat
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFCC0000),    // merah Akatsuki
          secondary: Color(0xFF8B0000),  // merah gelap
          surface: Color(0xFF1A1A1A),
          error: Color(0xFFFF4444),
        ),
        fontFamily: 'Orbitron',
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
