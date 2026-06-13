// views/onboarding.dart

import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dashboard.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // The content for your onboarding slides (Trivia & Features)
  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Smart Pet Care",
      "description": "feedIT syncs with your ESP32 hardware in real-time to ensure your furry friend never misses a meal.",
      "icon": Icons.memory_rounded,
      "color": AppTheme.brandTeal,
    },
    {
      "title": "Did you know? 🐾",
      "description": "A dog's sense of smell is up to 100,000 times more sensitive than a human's!",
      "icon": Icons.search_rounded,
      "color": AppTheme.brandOrange,
    },
    {
      "title": "Diet Management",
      "description": "Easily adjust feeding portions using Diet Mode to keep your pet at a healthy weight.",
      "icon": Icons.monitor_weight_rounded,
      "color": AppTheme.brandGold,
    },
    {
      "title": "Always Connected",
      "description": "Get instant alerts when the water bowl is empty or food is running low.",
      "icon": Icons.notifications_active_rounded,
      "color": AppTheme.brandTeal,
    },
  ];

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const DashboardView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.brandCreamBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button Top Right
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finishOnboarding,
                child: Text('Skip', style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w700, color: Colors.grey.shade600)),
              ),
            ),
            
            // Swipeable Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) {
                  setState(() {
                    _currentPage = value;
                  });
                },
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Placeholder for your illustrations
                        Container(
                          height: 200,
                          width: 200,
                          decoration: BoxDecoration(
                            color: _onboardingData[index]["color"].withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _onboardingData[index]["icon"],
                            size: 100,
                            color: _onboardingData[index]["color"],
                          ),
                        ),
                        const SizedBox(height: 48),
                        Text(
                          _onboardingData[index]["title"],
                          textAlign: TextAlign.center,
                          style: AppTheme.headerStyle(size: 28),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _onboardingData[index]["description"],
                          textAlign: TextAlign.center,
                          style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w500, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Bottom Controls (Dots and Next Button)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 32.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Animated Page Indicator Dots
                  Row(
                    children: List.generate(
                      _onboardingData.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? AppTheme.brandOrange : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  
                  // Next / Get Started Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.brandTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      elevation: 0,
                    ),
                    onPressed: () {
                      if (_currentPage == _onboardingData.length - 1) {
                        _finishOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(
                      _currentPage == _onboardingData.length - 1 ? "Get Started" : "Next",
                      style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}