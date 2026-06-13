import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeMainSubView extends StatefulWidget {
  const HomeMainSubView({super.key});

  @override
  State<HomeMainSubView> createState() => _HomeMainSubViewState();
}

class _HomeMainSubViewState extends State<HomeMainSubView> with TickerProviderStateMixin {
  String _activeMoodMeter = '👑 Content';

  late AnimationController _shakeController;
  late AnimationController _waveController;
  late AnimationController _particleController;

  int _alertId = 0;
  String? _alertMessage;
  Color? _alertColor;
  IconData? _alertIcon;
  
  bool _isDispensing = false; 

  // ---> NEW: Hero Image Storage Variable <---
  File? _heroImage;

  final List<String> _dogTriviaList = [
    "A dog's sense of smell is up to 100,000 times more sensitive than a human's!",
    "Dogs have three eyelids to completely protect and lubricate their vision fields.",
    "Pomeranians were originally much larger historical sled dogs before being downbred!",
    "Dogs sweat through their paw pads, which is why a damp paw print means they are cooling off.",
    "Your dog's nose print is completely unique, just like a human fingerprint!",
  ];

  @override
  void initState() {
    super.initState();
    _loadHeroImage(); // Load the saved hero image
    
    _shakeController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);
    _waveController = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat();
    _particleController = AnimationController(duration: const Duration(seconds: 3), vsync: this)..repeat();
  }

  // ---> NEW: Load Hero Image from Memory <---
  Future<void> _loadHeroImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('home_hero_image');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() {
        _heroImage = File(imagePath);
      });
    }
  }

  // ---> NEW: Pick Hero Image from Gallery <---
  Future<void> _pickHeroImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _heroImage = File(pickedFile.path);
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('home_hero_image', pickedFile.path);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _waveController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _logEventToFirestore(String eventType) async {
    try {
      await FirebaseFirestore.instance.collection('feed_logs').add({
        'type': eventType,
        'timestamp': FieldValue.serverTimestamp(),
        'source': 'mobile_app',
      });
    } catch (e) {
      debugPrint('Error logging to Firestore: $e');
    }
  }

  Future<void> _triggerFeederDispensation() async {
    if (_isDispensing) return; 

    setState(() => _isDispensing = true);
    _shakeController.forward(from: 0.0);
    final currentId = ++_alertId;

    try {
      await FirebaseFirestore.instance.collection('device_status').doc('current_state').set({'triggerFeed': true}, SetOptions(merge: true));
      await _logEventToFirestore('Manual Feed');

      setState(() {
        _alertMessage = "Command sent! ESP32 is dispensing... 🐾";
        _alertColor = AppTheme.brandTeal;
        _alertIcon = Icons.wifi_protected_setup_rounded;
        _activeMoodMeter = '⚡ Energetic';
      });

    } catch (e) {
      setState(() {
        _alertMessage = "Connection error. Make sure the app has internet.";
        _alertColor = Colors.red;
        _alertIcon = Icons.error_outline_rounded;
      });
    } finally {
      setState(() => _isDispensing = false);
    }

    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _alertId == currentId) setState(() => _alertMessage = null);
    });
  }

  double _getShakeOffset(double animationValue) => math.sin(animationValue * math.pi * 4) * 6.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final daySeed = now.year * 10000 + now.month * 100 + now.day;
    final currentTrivia = _dogTriviaList[math.Random(daySeed).nextInt(_dogTriviaList.length)];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_alertMessage != null) _buildAlertBox(),

            // ---> NEW: TAPPABLE HERO IMAGE <---
            GestureDetector(
              onTap: _pickHeroImage,
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(24),
                  image: _heroImage != null
                      ? DecorationImage(image: FileImage(_heroImage!), fit: BoxFit.cover)
                      // Fallback default image if none selected
                      : const DecorationImage(
                          image: NetworkImage('https://images.unsplash.com/photo-1543466835-00a7907e9de1?auto=format&fit=crop&q=80&w=800'),
                          fit: BoxFit.cover,
                        ),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))
                  ]
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter, end: Alignment.topCenter,
                          colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      alignment: Alignment.bottomLeft,
                      child: Text('Good Morning,\nShiba & Kimchi!', style: AppTheme.headerStyle(size: 24, color: Colors.white)),
                    ),
                    Positioned(
                      top: 12, right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle),
                        child: const Icon(Icons.edit, color: Colors.white, size: 16),
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            
            Text('Daily Mood O-Meter', style: AppTheme.headerStyle(size: 20)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: AppTheme.flatCardDecoration,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildMoodChip('🥱 Sleepy'), const SizedBox(width: 8),
                    _buildMoodChip('⚡ Energetic'), const SizedBox(width: 8),
                    _buildMoodChip('😋 Hungry'), const SizedBox(width: 8),
                    _buildMoodChip('👑 Content'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            Text('Live Supply Gauges', style: AppTheme.headerStyle(size: 22)),
            const SizedBox(height: 14),
            
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('device_status').doc('current_state').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator(color: AppTheme.brandTeal)));
                }

                if (snapshot.hasError || !snapshot.hasData || snapshot.data?.data() == null) {
                  return Row(
                    children: [
                      _buildGaugeCard('Food Level', 'Error', Colors.red, Icons.error_outline, isFood: true),
                      const SizedBox(width: 12),
                      _buildGaugeCard('Water Level', 'Error', Colors.red, Icons.error_outline, isFood: false),
                    ],
                  );
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;
                return Row(
                  children: [
                    _buildGaugeCard('Food Level', data['foodLevel'] ?? 'Empty', theme.colorScheme.primary, Icons.pets, isFood: true),
                    const SizedBox(width: 12),
                    _buildGaugeCard('Water Level', data['waterLevel'] ?? 'Empty', theme.colorScheme.secondary, Icons.opacity, isFood: false),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),

            Text('Quick Feed Controls', style: AppTheme.headerStyle(size: 22)),
            const SizedBox(height: 14),
            
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('device_status').doc('current_state').snapshots(),
              builder: (context, snapshot) {
                bool isFastMode = false;
                if (snapshot.hasData && snapshot.data?.data() != null) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  isFastMode = data['activeMode'] == 'Fast Mode 🚫';
                }

                return GestureDetector(
                  onTap: isFastMode ? () {
                    final currentId = ++_alertId;
                    setState(() {
                      _alertMessage = "Manual feeding is disabled while Fast Mode is active.";
                      _alertColor = Colors.red;
                      _alertIcon = Icons.do_not_disturb_alt_rounded;
                    });
                    Future.delayed(const Duration(seconds: 4), () {
                      if (mounted && _alertId == currentId) setState(() => _alertMessage = null);
                    });
                  } : _triggerFeederDispensation,
                  child: AnimatedBuilder(
                    animation: _shakeController,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(isFastMode ? 0 : _getShakeOffset(_shakeController.value), 0),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: AppTheme.flatCardDecoration,
                        child: Row(
                          children: [
                            Opacity(
                              opacity: isFastMode ? 0.4 : 1.0, 
                              child: _buildFeederIcon(theme),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Dispense Kibble', style: AppTheme.bodyStyle(size: 15, weight: FontWeight.w900, color: isFastMode ? Colors.grey : Colors.black)),
                                  Text(
                                    isFastMode ? 'Disabled during Fast Mode' : 'Rattles crunchy food instantly', 
                                    style: AppTheme.bodyStyle(size: 11, weight: FontWeight.w600, color: isFastMode ? Colors.red.shade300 : Colors.grey.shade600)
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isFastMode ? Colors.red.shade100 : (_isDispensing ? Colors.grey : theme.colorScheme.primary), 
                                borderRadius: BorderRadius.circular(14)
                              ),
                              child: Text(
                                isFastMode ? 'Paused' : (_isDispensing ? 'Sending...' : 'Feed Now'), 
                                style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w900, color: isFastMode ? Colors.red : Colors.white)
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
            ),
            const SizedBox(height: 28),

            Text('Trivia of the Day 🐾', style: AppTheme.headerStyle(size: 22)),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.flatCardDecoration,
              child: Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 14),
                  Expanded(child: Text(currentTrivia, style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w600))),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGaugeCard(String title, String status, Color defaultColor, IconData defaultIcon, {required bool isFood}) {
    String mainText = '';
    String subText = '';
    IconData centerIcon = defaultIcon;
    Color activeColor = defaultColor;

    if (title == 'Food Level') {
      if (status == 'Full') { mainText = 'Bowl is Full'; subText = 'Plenty of kibble'; centerIcon = Icons.food_bank_rounded; } 
      else if (status == 'Low') { mainText = 'Bowl is Low'; subText = 'Refill soon'; centerIcon = Icons.restaurant; activeColor = Colors.orange; } 
      else { mainText = 'Bowl is Empty'; subText = 'Needs refill!'; centerIcon = Icons.hourglass_empty_rounded; activeColor = Colors.red; }
    } else {
      if (status == 'Full') { mainText = 'Water Full'; subText = 'Hydrated'; centerIcon = Icons.water_drop_rounded; } 
      else if (status == 'Low') { mainText = 'Water Low'; subText = 'Refill soon'; centerIcon = Icons.opacity; activeColor = Colors.orange; } 
      else { mainText = 'No Water'; subText = 'Needs refill!'; centerIcon = Icons.water_damage_rounded; activeColor = Colors.red; }
    }

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: AppTheme.flatCardDecoration,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center, 
              children: [
                Icon(defaultIcon, size: 14, color: Colors.grey.shade500), 
                const SizedBox(width: 6), 
                Flexible(child: Text(title, style: AppTheme.bodyStyle(size: 11, weight: FontWeight.w800, color: Colors.grey.shade600), overflow: TextOverflow.ellipsis))
              ]
            ),
            const SizedBox(height: 16),
            
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: activeColor.withValues(alpha: 0.3), width: 2),
              ),
              child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (status != 'Empty') 
                      AnimatedBuilder(
                        animation: isFood ? _particleController : _waveController,
                        builder: (context, child) {
                          if (isFood) {
                            return Transform.translate(
                              offset: Offset(0, (_particleController.value * 64) - 32),
                              child: Opacity(opacity: 0.3, child: Icon(Icons.circle, size: 8, color: activeColor)),
                            );
                          } else {
                            return Transform.translate(
                              offset: Offset(math.sin(_waveController.value * math.pi * 2) * 4, 0),
                              child: Container(
                                margin: const EdgeInsets.only(top: 20),
                                decoration: BoxDecoration(
                                  color: activeColor.withValues(alpha: 0.2),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30))
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    Icon(centerIcon, size: 32, color: activeColor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(mainText, style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w900, color: activeColor), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(subText, style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w600, color: Colors.grey.shade500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildFeederIcon(ThemeData theme) {
    return SizedBox(height: 70, width: 60, child: Stack(alignment: Alignment.topCenter, children: [
      Container(width: 42, height: 56, decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.colorScheme.primary, width: 2))),
      Positioned(top: 10, child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.brandTeal, shape: BoxShape.circle))),
      Positioned(bottom: 4, child: Container(width: 50, height: 14, decoration: BoxDecoration(color: const Color(0xFFE5DCD0), borderRadius: const BorderRadius.vertical(top: Radius.circular(4), bottom: Radius.circular(8)), border: Border.all(color: const Color(0xFF9E9488), width: 1.5)))),
    ]));
  }

  Widget _buildMoodChip(String label) {
    bool selected = _activeMoodMeter == label;
    return InkWell(
      onTap: () => setState(() => _activeMoodMeter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
        child: Text(label, style: AppTheme.bodyStyle(size: 11, weight: FontWeight.w900, color: selected ? Colors.white : Colors.black54)),
      ),
    );
  }

  Widget _buildAlertBox() => Container(
    width: double.infinity, padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(bottom: 20),
    decoration: BoxDecoration(color: _alertColor!.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(22)),
    child: Row(children: [Icon(_alertIcon, color: _alertColor, size: 22), const SizedBox(width: 12), Expanded(child: Text(_alertMessage!, style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w800, color: _alertColor!)))]),
  );
}