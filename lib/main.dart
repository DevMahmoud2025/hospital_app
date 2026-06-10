import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/preferences_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Preferences Service
  final prefsService = await PreferencesService.init();
  
  runApp(MyApp(prefsService: prefsService));
}

class MyApp extends StatefulWidget {
  final PreferencesService prefsService;

  const MyApp({super.key, required this.prefsService});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    // Load persisted theme preference
    _themeMode = widget.prefsService.isDarkMode() ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.dark) {
        _themeMode = ThemeMode.light;
        widget.prefsService.setDarkMode(false);
      } else {
        _themeMode = ThemeMode.dark;
        widget.prefsService.setDarkMode(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دليل خدمات معهد الكبد القومي',
      debugShowCheckedModeBanner: false,
      
      // Force Arabic RTL localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'AE'),
      ],
      locale: const Locale('ar', 'AE'),
      
      themeMode: _themeMode,
      
      // Custom Medical Light Theme
      theme: ThemeData(
        brightness: Brightness.light,
        fontFamily: 'Cairo',
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0b5e7e),
          primary: const Color(0xFF0b5e7e),
          secondary: const Color(0xFF1b7a3d),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 4,
          shadowColor: Colors.black26,
          backgroundColor: Color(0xFF0b5e7e),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        useMaterial3: true,
      ),
      
      // Custom Medical Dark Theme
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Cairo',
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0b5e7e),
          primary: const Color(0xFF0b5e7e),
          secondary: const Color(0xFF1b7a3d),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
          backgroundColor: Color(0xFF1E293B),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        useMaterial3: true,
      ),
      
      home: SplashScreen(
        prefsService: widget.prefsService,
        onThemeToggle: toggleTheme,
      ),
    );
  }
}
