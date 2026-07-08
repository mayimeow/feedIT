import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // <-- ADDED THIS IMPORT
import 'firebase_options.dart';                    
import 'core/theme.dart';
import 'views/onboarding.dart';
import 'services/notification.dart';

void main() async {
  // Ensure bindings are initialized before calling async setup methods
  WidgetsFlutterBinding.ensureInitialized();
  
  // <-- ADDED THIS LINE: Load the .env file BEFORE Firebase boots up
  await dotenv.load(fileName: ".env"); 

  // Initialize Firebase before anything else boots up
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize the local notification engine
  await LocalNotificationService.init();

  runApp(const FeedItProductionApp());
}

class FeedItProductionApp extends StatelessWidget {
  const FeedItProductionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'feedIT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // SET HOME TO ONBOARDING VIEW
      home: const OnboardingView(),
    );
  }
}