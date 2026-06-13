import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../core/theme.dart';
import 'home.dart';
import 'schedule.dart'; 
import 'analytics.dart'; 
import 'profile.dart'; 
import '../services/notification.dart'; // Make sure this path is correct!

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  // Watcher Variables
  StreamSubscription<DocumentSnapshot>? _firebaseWatcher;
  String _previousFoodState = 'Full';
  String _previousWaterState = 'Full';

  @override
  void initState() {
    super.initState();
    _pages = [
      const HomeMainSubView(),
      const ScheduleView(),
      const AnalyticsView(),
      const ProfileView(),
    ];

    _startHardwareWatcher();
  }

  // ---> NEW: The Silent Hardware Watcher <---
  void _startHardwareWatcher() {
    _firebaseWatcher = FirebaseFirestore.instance
        .collection('device_status')
        .doc('current_state')
        .snapshots()
        .listen((snapshot) async {
      
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data() as Map<String, dynamic>;
        final currentFood = data['foodLevel'] ?? 'Empty';
        final currentWater = data['waterLevel'] ?? 'Empty';

        final prefs = await SharedPreferences.getInstance();
        
        // 1. Check Water (Only alert when it crosses from Full/Low into Empty)
        if (currentWater == 'Empty' && _previousWaterState != 'Empty') {
          bool wantsWaterAlerts = prefs.getBool('pref_water_empty') ?? true;
          if (wantsWaterAlerts) {
            LocalNotificationService.showInstantAlert(
              id: 901, 
              title: '💧 Water Empty!', 
              body: 'Your pets are out of water. Please refill the reservoir.'
            );
          }
        }

        // 2. Check Food (Alerts on Empty or Low)
        if ((currentFood == 'Low' || currentFood == 'Empty') && _previousFoodState == 'Full') {
          bool wantsFoodAlerts = prefs.getBool('pref_food_low') ?? true;
          if (wantsFoodAlerts) {
            LocalNotificationService.showInstantAlert(
              id: 902, 
              title: '🐾 Kibble Running Low', 
              body: 'The main food hopper is dropping low. Refill soon!'
            );
          }
        }

        // Update memory for the next loop
        _previousFoodState = currentFood;
        _previousWaterState = currentWater;
      }
    });
  }

  @override
  void dispose() {
    _firebaseWatcher?.cancel(); // Kill the watcher when app closes
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('feedIT', style: AppTheme.headerStyle(size: 28, color: theme.colorScheme.primary)),
        backgroundColor: AppTheme.brandCreamBackground, 
        elevation: 0,
        scrolledUnderElevation: 0, 
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Icon(Icons.pets_rounded, color: theme.colorScheme.primary.withValues(alpha: 0.7), size: 24),
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade100, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: AppTheme.bodyStyle(size: 11, weight: FontWeight.w700),
          unselectedLabelStyle: AppTheme.bodyStyle(size: 11, weight: FontWeight.w500),
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Scheduler'),
            BottomNavigationBarItem(icon: Icon(Icons.insert_chart_rounded), label: 'Analytics'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}