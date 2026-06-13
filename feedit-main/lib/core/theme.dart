import 'package:flutter/material.dart';

class AppTheme {
  // Bolder, highly saturated organic palette matching your reference panel layers
  static const Color brandOrange = Color(0xFFED802A); 
  static const Color brandTeal = Color(0xFF38928A);   
  static const Color brandGold = Color(0xFFEDC45A);   
  static const Color brandCreamBackground = Color(0xFFFAF4EB); 

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: brandCreamBackground,
      colorScheme: const ColorScheme.light(
        primary: brandOrange,
        secondary: brandTeal,
        error: brandGold,
        surface: Colors.white, 
      ),
    );
  }

  // Smooth flat container definition with ultra-subtle ambient depth shadows
  static BoxDecoration get flatCardDecoration {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF1E272C).withValues(alpha: 0.04),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static TextStyle headerStyle({required double size, Color color = const Color(0xFF1E272C)}) {
    return TextStyle(
      fontFamily: 'Playfair Display', 
      fontWeight: FontWeight.w900,
      fontSize: size,
      color: color,
      letterSpacing: -0.5,
    );
  }

  static TextStyle bodyStyle({required double size, FontWeight weight = FontWeight.w600, Color color = const Color(0xFF2C3E50)}) {
    return TextStyle(
      fontFamily: 'Montserrat', 
      fontWeight: weight,
      fontSize: size,
      color: color,
    );
  }
}