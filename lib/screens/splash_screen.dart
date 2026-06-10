import 'dart:async';

import 'package:flutter/material.dart';
import '../services/preferences_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  final PreferencesService prefsService;
  final VoidCallback onThemeToggle;

  const SplashScreen({super.key, required this.prefsService, required this.onThemeToggle});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), _navigateToHome);
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          prefsService: widget.prefsService,
          onThemeToggle: widget.onThemeToggle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: brightness == Brightness.dark ? const Color(0xFF0F172A) : const Color(0xFFF4F7F9),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 280,
                height: 280,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    const BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/logo.jpeg',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'معهد الكبد القومي',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: brightness == Brightness.dark ? Colors.white : const Color(0xFF0b5e7e),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'دليل الخدمات الطبية',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  color: brightness == Brightness.dark ? Colors.grey.shade400 : Colors.blueGrey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
