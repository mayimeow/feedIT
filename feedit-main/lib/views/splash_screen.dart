// views/splash_screen.dart

import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import '../core/theme.dart';
import 'dashboard.dart';

class SplashScreenView extends StatefulWidget {
  const SplashScreenView({super.key});

  @override
  State<SplashScreenView> createState() => _SplashScreenViewState();
}

class _SplashScreenViewState extends State<SplashScreenView> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  String _currentTrivia = "";

  final List<String> _splashTrivia = [
    // Dog Trivia
    "A dog's sense of smell is up to 100,000 times more sensitive than a human's! 🐾",
    "Dogs have three eyelids to protect and lubricate their eyes.",
    "Your dog's nose print is completely unique, just like a human fingerprint!",
    // Cat Trivia
    "Cats can rotate their ears 180 degrees to pinpoint sounds. 🐱",
    "A cat's purr vibrates at a frequency that can actually promote tissue healing.",
    "Cats sleep for 12 to 16 hours a day. Must be nice!",
    // App Trivia
    "feedIT syncs with your ESP32 hardware in real-time to keep your pets happy.",
    "Did you know? You can adjust feeding portions in Diet Mode! 📉",
    "feedIT ensures your furry friend never misses a meal.",
  ];

  @override
  void initState() {
    super.initState();
    
    // Pick a random trivia string
    final random = math.Random();
    _currentTrivia = _splashTrivia[random.nextInt(_splashTrivia.length)];

    // Setup the fade-in animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _fadeController.forward();

    // Wait 4 seconds, then navigate to the Dashboard
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const DashboardView(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              // Smooth fade transition to the dashboard
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.brandCreamBackground,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // App Logo / Branding
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.brandTeal.withValues(alpha: 0.15),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: const Icon(
                  Icons.pets_rounded,
                  size: 80,
                  color: AppTheme.brandOrange,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'feedIT',
                style: AppTheme.headerStyle(size: 42, color: AppTheme.brandTeal),
              ),
              Text(
                'Smart Pet Care',
                style: AppTheme.bodyStyle(size: 16, weight: FontWeight.w600, color: Colors.grey.shade600),
              ),
              
              const Spacer(),

              // Dynamic Trivia Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded, color: AppTheme.brandGold, size: 28),
                      const SizedBox(height: 12),
                      Text(
                        _currentTrivia,
                        textAlign: TextAlign.center,
                        style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w700, color: const Color(0xFF2C3E50)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}