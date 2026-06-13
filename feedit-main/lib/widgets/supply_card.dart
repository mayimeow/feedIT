import 'package:flutter/material.dart';
import '../core/theme.dart';

class SupplyCard extends StatelessWidget {
  final String title;
  final String valueText;
  final double percentage; 
  final IconData icon;
  final Color statusColor;

  const SupplyCard({
    super.key,
    required this.title,
    required this.valueText,
    required this.percentage,
    required this.icon,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: AppTheme.flatCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: statusColor, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w500, color: Colors.grey.shade600)),
                  const SizedBox(height: 2),
                  Text(valueText, style: AppTheme.bodyStyle(size: 16, weight: FontWeight.w800, color: const Color(0xFF1E272C))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Sleek, minimal flat layout progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 10,
              backgroundColor: const Color(0xFFF2F2F2),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
        ],
      ),
    );
  }
}