import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ADDED: To sync mode globally
import '../core/theme.dart';
import '../services/notification.dart'; 

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  String _activeMode = 'Standard';
  String _lastResetDate = DateTime.now().toString().split(' ')[0];
  String _currentTip = "";

  final List<Map<String, dynamic>> _schedules = [
    {'id': '1', 'time': '07:00 AM', 'title': 'Morning Breakfast', 'isActive': true, 'isStamped': false},
    {'id': '2', 'time': '06:00 PM', 'title': 'Evening Dinner', 'isActive': true, 'isStamped': false},
  ];

  final List<String> _dogNutritionTips = [
    "✅ Good: Blueberries are full of antioxidants and make a great treat for dogs!",
    "❌ Bad: Never give grapes or raisins; they are toxic to dogs even in small amounts.",
    "✅ Good: Plain, cooked chicken is an excellent source of protein for dogs.",
    "❌ Bad: Onions, garlic, and chives can damage a dog’s red blood cells.",
    "✅ Good: Carrots are great for dogs' teeth and provide healthy beta-carotene.",
    "❌ Bad: Chocolate contains theobromine, which is dangerous for all dogs.",
    "✅ Good: Pumpkin puree (not pie filling) is wonderful for digestive health."
  ];

  @override
  void initState() {
    super.initState();
    _checkAndResetStamps();
    _currentTip = _dogNutritionTips[Random().nextInt(_dogNutritionTips.length)];
    _syncNotifications(); 
    
    // ADDED: Fetch the current mode from Firebase on load
    FirebaseFirestore.instance.collection('device_status').doc('current_state').get().then((doc) {
      if (doc.exists && mounted) {
        setState(() {
          _activeMode = doc.data()?['activeMode'] ?? 'Standard';
        });
      }
    });
  }

  void _checkAndResetStamps() {
    String today = DateTime.now().toString().split(' ')[0];
    if (_lastResetDate != today) {
      setState(() {
        for (var s in _schedules) { s['isStamped'] = false;}
        _lastResetDate = today;
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  TimeOfDay _parseTimeString(String timeString) {
    final parts = timeString.split(' ');
    final timeParts = parts[0].split(':');
    int h = int.parse(timeParts[0]);
    int m = int.parse(timeParts[1]);
    if (parts.length > 1) {
      if (parts[1] == 'PM' && h != 12) h += 12;
      if (parts[1] == 'AM' && h == 12) h = 0;
    }
    return TimeOfDay(hour: h, minute: m);
  }

  void _syncNotifications() {
    LocalNotificationService.cancelAll();
    if (_activeMode == 'Fast Mode 🚫') return;

    for (int i = 0; i < _schedules.length; i++) {
      final s = _schedules[i];
      if (s['isActive']) {
        final time = _parseTimeString(s['time']);
        LocalNotificationService.scheduleDailyFeeding(
          i, 
          s['title'], 
          '', 
          time,
        );
      }
    }
  }

  Future<void> _pickTime(BuildContext context, Map<String, dynamic>? schedule) async {
    TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() {
        if (schedule != null) {
          schedule['time'] = _formatTime(picked);
        } else {
          _schedules.add({'id': DateTime.now().toString(), 'time': _formatTime(picked), 'title': 'New Reminder', 'isActive': true, 'isStamped': false});
        }
      });
      _syncNotifications(); 
    }
  }

  void _showScheduleFormModal({Map<String, dynamic>? schedule}) {
    final titleController = TextEditingController(text: schedule?['title'] ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(top: 24, left: 24, right: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(schedule != null ? 'Modify Reminder' : 'Add Feeding Reminder', style: AppTheme.headerStyle(size: 20)),
          const SizedBox(height: 20),
          TextFormField(controller: titleController, decoration: const InputDecoration(labelText: 'Reminder Name')),
          const SizedBox(height: 20),
          Row(children: [
            if (schedule != null) 
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red), 
                  onPressed: () { 
                    setState(() => _schedules.remove(schedule)); 
                    _syncNotifications(); 
                    Navigator.pop(context); 
                  }, 
                  child: const Text('Delete')
                )
              ),
            if (schedule != null) const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                onPressed: () {
                  setState(() { if (schedule != null) schedule['title'] = titleController.text; });
                  Navigator.pop(context);
                  _pickTime(context, schedule);
                },
                child: Text(schedule != null ? 'Update' : 'Set Time'),
              )
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeSchedules = _schedules.where((s) => s['isActive']).toList();
    final allCrunched = activeSchedules.isNotEmpty && activeSchedules.every((s) => s['isStamped']);
    final isFeederPaused = _activeMode == 'Fast Mode 🚫';

    return Scaffold(
      appBar: AppBar(title: Text('Scheduler', style: AppTheme.headerStyle(size: 26))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            _buildModeToggle(), 
            
            if (isFeederPaused) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity, 
                padding: const EdgeInsets.all(16), 
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)), 
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Feeder is paused. All feeding reminders and manual controls are currently disabled.', 
                        style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w700, color: Colors.red.shade700)
                      ),
                    ),
                  ],
                ),
              )
            ],
            const SizedBox(height: 24),
            
            Container(
              width: double.infinity, 
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(
                color: isFeederPaused ? Colors.grey.shade400 : (_activeMode == 'Diet Mode 📉' ? Colors.orange : Colors.teal), 
                borderRadius: BorderRadius.circular(20)
              ), 
              child: Row(
                children: [
                  Icon(isFeederPaused ? Icons.do_not_disturb_alt_rounded : Icons.notifications_active_rounded, color: Colors.white, size: 40),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start, 
                    children: [
                      Text(isFeederPaused ? 'Status' : 'Next Alert', style: AppTheme.bodyStyle(size: 12, color: Colors.white70)),
                      Text(isFeederPaused ? 'Fasting Active' : (allCrunched ? 'All done!' : 'Reminders Active'), style: AppTheme.headerStyle(size: 18, color: Colors.white)),
                    ]
                  )
                ]
              )
            ),
            const SizedBox(height: 24),

            if (!isFeederPaused) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                children: [
                  Text('Daily Timeline Reminders', style: AppTheme.headerStyle(size: 18)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white), 
                    icon: const Icon(Icons.add, size: 18), 
                    label: const Text('Add'), 
                    onPressed: () => _showScheduleFormModal(),
                  ),
                ]
              ),
              const SizedBox(height: 12),
              
              ..._schedules.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4), 
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    Column(
                      children: [
                        Container(width: 12, height: 12, decoration: BoxDecoration(color: item['isActive'] ? Colors.teal : Colors.grey, shape: BoxShape.circle)), 
                        Container(width: 2, height: 60, color: Colors.grey.shade300)
                      ]
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16), 
                        decoration: AppTheme.flatCardDecoration, 
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _showScheduleFormModal(schedule: item), 
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start, 
                                  children: [
                                    Text(item['time'], style: AppTheme.bodyStyle(size: 16, weight: FontWeight.w900)), 
                                    Text(item['title'], style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w800)), 
                                    if (_activeMode == 'Diet Mode 📉') 
                                      const Text('Reduced portion size', style: TextStyle(fontSize: 10, color: Colors.orange, fontWeight: FontWeight.bold))
                                  ]
                                )
                              )
                            ),
                            Switch(
                              value: item['isActive'], 
                              activeThumbColor: Colors.teal, 
                              onChanged: (v) {
                                setState(() => item['isActive'] = v);
                                _syncNotifications(); 
                              }
                            )
                          ]
                        )
                      )
                    )
                  ]
                )
              )),
              const SizedBox(height: 32),
              
              Text('Manual Feeding Stamp Box', style: AppTheme.headerStyle(size: 18)),
              const SizedBox(height: 16),
              Column(
                children: activeSchedules.map((m) {
                  bool isDone = m['isStamped'];
                  return GestureDetector(
                    onTap: () => setState(() => m['isStamped'] = !isDone), 
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12), 
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), 
                      decoration: BoxDecoration(
                        color: isDone ? Colors.teal.withValues(alpha: 0.05) : Colors.white, 
                        borderRadius: BorderRadius.circular(16), 
                        border: Border.all(color: isDone ? Colors.teal.withValues(alpha: 0.5) : Colors.grey.shade300, width: 2),
                        boxShadow: isDone ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))]
                      ), 
                      child: Row(
                        children: [
                          Icon(isDone ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: isDone ? Colors.teal : Colors.grey.shade400, size: 32),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start, 
                              children: [
                                Text(
                                  m['title'], 
                                  style: AppTheme.bodyStyle(size: 15, weight: FontWeight.w900, color: isDone ? Colors.teal.shade700 : Colors.black87).copyWith(
                                    decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                                    decorationColor: Colors.teal.shade700, decorationThickness: 2,
                                  )
                                ), 
                                const SizedBox(height: 4),
                                Text(
                                  isDone ? 'Fed manually near ${m['time']}' : 'Reminder set for ${m['time']}', 
                                  style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w600, color: isDone ? Colors.teal.shade600 : Colors.grey.shade500)
                                )
                              ]
                            )
                          ),
                          if (isDone) 
                            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.star_rounded, color: Colors.orange, size: 20))
                        ]
                      )
                    )
                  );
                }).toList()
              ),
              const SizedBox(height: 16),
            ] else ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40.0),
                  child: Column(
                    children: [
                      Icon(Icons.access_time_filled_rounded, size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('Reminders Suspended', style: AppTheme.headerStyle(size: 18, color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      Text('Switch to Standard or Diet mode\nto view and manage feeding reminders.', textAlign: TextAlign.center, style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w500, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ),
            ],
            
            Center(
              child: Column(
                children: [
                  if (!isFeederPaused) 
                    Text(allCrunched ? 'All meals crunched for today! 🐾✨' : 'Awaiting manual feedings... 🕒', style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w600, color: Colors.grey.shade600)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16), 
                    decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.orange.withValues(alpha: 0.2))), 
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_rounded, color: Colors.orange, size: 24), 
                        const SizedBox(width: 12), 
                        Expanded(child: Text(_currentTip, style: AppTheme.bodyStyle(size: 11, weight: FontWeight.w500, color: Colors.black87)))
                      ]
                    )
                  )
                ]
              )
            ),
            const SizedBox(height: 32)
          ]
        )
      ),
    );
  }

  Widget _buildModeToggle() {
    Color modeColor = _activeMode == 'Diet Mode 📉' ? Colors.orange : (_activeMode == 'Fast Mode 🚫' ? Colors.red : Colors.teal);

    return Container(
      width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: AppTheme.flatCardDecoration.copyWith(border: Border.all(color: modeColor.withValues(alpha: 0.3), width: 2)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _activeMode, icon: Icon(Icons.expand_circle_down_rounded, color: modeColor), isExpanded: true, borderRadius: BorderRadius.circular(24), dropdownColor: Colors.white,
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() => _activeMode = newValue);
              _syncNotifications(); 
              
              // ADDED: Push the selected mode to Firebase so the Home page knows about it
              FirebaseFirestore.instance.collection('device_status').doc('current_state').set({
                'activeMode': newValue,
              }, SetOptions(merge: true));
            }
          },
          items: ['Standard', 'Diet Mode 📉', 'Fast Mode 🚫'].map((String value) {
            bool isSelected = value == _activeMode;
            return DropdownMenuItem<String>(
              value: value,
              child: Row(
                children: [
                  Icon(value == 'Standard' ? Icons.pets : (value == 'Diet Mode 📉' ? Icons.monitor_weight_rounded : Icons.do_not_disturb_alt_rounded), color: isSelected ? modeColor : Colors.grey.shade400, size: 20),
                  const SizedBox(width: 12),
                  Text(value, style: AppTheme.bodyStyle(size: 15, weight: isSelected ? FontWeight.w900 : FontWeight.w600, color: isSelected ? modeColor : Colors.black87)),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}