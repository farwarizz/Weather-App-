import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CuteWeatherApp());
}

class CuteWeatherApp extends StatefulWidget {
  const CuteWeatherApp({super.key});

  @override
  State<CuteWeatherApp> createState() => _CuteWeatherAppState();
}

class _CuteWeatherAppState extends State<CuteWeatherApp> {
  bool _darkTheme = false;

  void _toggleTheme(bool value) {
    setState(() {
      _darkTheme = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cute Weather',
      debugShowCheckedModeBanner: false,
      themeMode: _darkTheme ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8FD3C7),
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: SplashScreen(
        themeValue: _darkTheme,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}
