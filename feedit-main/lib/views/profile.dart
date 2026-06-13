import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final Map<String, String> _petData = {
    'Pet Name': 'Shiba & Kimchi',
    'Breed Family': 'Pomeranian Duo',
    'Weight Metric (kg)': '4.2 kg',
    'Target Weight (kg)': '4.5 kg', 
    'Pet Birthday': '05/25/2022',
  };

  bool _notifyWaterEmpty = true;
  bool _notifyFoodLow = true;
  bool _notifyFeedSuccess = false;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadSavedImage(); 
    _loadNotificationPreferences(); // Loads your saved toggles!
  }

  // Load image from phone memory
  Future<void> _loadSavedImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('pet_profile_image');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() {
        _profileImage = File(imagePath);
      });
    }
  }

  // Load toggle switches from phone memory
  Future<void> _loadNotificationPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifyWaterEmpty = prefs.getBool('pref_water_empty') ?? true;
      _notifyFoodLow = prefs.getBool('pref_food_low') ?? true;
      _notifyFeedSuccess = prefs.getBool('pref_feed_success') ?? false;
    });
  }

  // Save toggle switches to phone memory
  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // Pick an image from the gallery
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pet_profile_image', pickedFile.path);
    }
  }

  DateTime _parseDate(String dateStr) {
    try {
      final parts = dateStr.split('/');
      return DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
    } catch (_) {
      return DateTime.now();
    }
  }

  Future<void> _pickDate(String key, String currentValue) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _parseDate(currentValue),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      String formattedDate = "${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}/${picked.year}";
      setState(() => _petData[key] = formattedDate);
    }
  }

  void _showEditModal(String key, String currentValue) {
    if (key == 'Pet Birthday') {
      _pickDate(key, currentValue);
      return;
    }

    final controller = TextEditingController(text: currentValue);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(top: 24, left: 24, right: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Edit $key', style: AppTheme.headerStyle(size: 20)),
          const SizedBox(height: 20),
          TextFormField(controller: controller, decoration: InputDecoration(labelText: key)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () {
                setState(() => _petData[key] = controller.text);
                Navigator.pop(context);
              },
              child: const Text('Save Changes'),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), 
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Owner Info', style: AppTheme.headerStyle(size: 18)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.flatCardDecoration,
            child: Row(children: [
              CircleAvatar(radius: 26, backgroundColor: theme.scaffoldBackgroundColor, child: const Icon(Icons.person, color: Colors.black54)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Samantha Heart', style: AppTheme.bodyStyle(size: 15, weight: FontWeight.w800)), 
                Text('samantha.heart@example.com', style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w500, color: Colors.grey))
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          Text('Hardware Management', style: AppTheme.headerStyle(size: 18)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.flatCardDecoration.copyWith(
              border: Border.all(color: Colors.teal.withValues(alpha: 0.3), width: 1.5)
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.router_rounded, color: Colors.teal),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('feedIT Primary Hub', style: AppTheme.bodyStyle(size: 15, weight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          StreamBuilder<DocumentSnapshot>(
                            stream: FirebaseFirestore.instance.collection('device_status').doc('current_state').snapshots(),
                            builder: (context, snapshot) {
                              String lastSyncText = 'Checking connection...';
                              Color syncColor = Colors.grey;

                              if (snapshot.hasData && snapshot.data?.data() != null) {
                                final data = snapshot.data!.data() as Map<String, dynamic>;
                                
                                if (data['last_heartbeat'] != null) {
                                  Timestamp tb = data['last_heartbeat'];
                                  DateTime time = tb.toDate();
                                  Duration diff = DateTime.now().difference(time);
                                  
                                  if (diff.inMinutes < 2) {
                                    lastSyncText = 'Online • Synced just now';
                                    syncColor = Colors.teal;
                                  } else {
                                    lastSyncText = 'Offline • Last seen ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
                                    syncColor = Colors.red;
                                  }
                                } else {
                                   lastSyncText = 'Online • Data streaming';
                                   syncColor = Colors.teal;
                                }
                              }
                              return Row(
                                children: [
                                  Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: syncColor)),
                                  const SizedBox(width: 6),
                                  Text(lastSyncText, style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w600, color: Colors.grey.shade600)),
                                ],
                              );
                            }
                          )
                        ],
                      ),
                    ),
                    const Icon(Icons.wifi_rounded, color: Colors.teal)
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('Pet Identity Card', style: AppTheme.headerStyle(size: 18)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.flatCardDecoration,
            child: Column(children: [
              
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 40, 
                      backgroundColor: theme.scaffoldBackgroundColor,
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null 
                          ? Icon(Icons.pets, size: 34, color: theme.colorScheme.primary) 
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.teal, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                    )
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              ..._petData.entries.map((entry) => _buildEditableField(entry.key, entry.value)),
            ]),
          ),
          const SizedBox(height: 24),

          Text('Alert Preferences', style: AppTheme.headerStyle(size: 18)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.flatCardDecoration,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Water Empty Alerts', style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w700)),
                  subtitle: Text('Critical warnings when the water bowl is dry.', style: AppTheme.bodyStyle(size: 11, color: Colors.grey)),
                  value: _notifyWaterEmpty,
                  activeThumbColor: Colors.teal, // DEPRECATION FIXED
                  onChanged: (v) {
                    setState(() => _notifyWaterEmpty = v);
                    _savePreference('pref_water_empty', v);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text('Low Food Alerts', style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w700)),
                  subtitle: Text('Notifies you when kibble levels drop below 20%.', style: AppTheme.bodyStyle(size: 11, color: Colors.grey)),
                  value: _notifyFoodLow,
                  activeThumbColor: Colors.teal, // DEPRECATION FIXED
                  onChanged: (v) {
                    setState(() => _notifyFoodLow = v);
                    _savePreference('pref_food_low', v);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text('Successful Feed Confirmations', style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w700)),
                  subtitle: Text('Routine notifications every time food dispenses.', style: AppTheme.bodyStyle(size: 11, color: Colors.grey)),
                  value: _notifyFeedSuccess,
                  activeThumbColor: Colors.teal, // DEPRECATION FIXED
                  onChanged: (v) {
                    setState(() => _notifyFeedSuccess = v);
                    _savePreference('pref_feed_success', v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ])
      ),
    );
  }

  Widget _buildEditableField(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0), 
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w600, color: Colors.grey)),
      subtitle: Text(value, style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w700)),
      trailing: const Icon(Icons.edit, size: 16, color: Colors.teal),
      onTap: () => _showEditModal(label, value),
    )
  );
}