import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../core/theme.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  bool _isWeeklyView = true;

  String _formatTimestamp(Timestamp timestamp) {
    final dateTime = timestamp.toDate();
    final hour = dateTime.hour == 0 ? 12 : (dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour);
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.month}/${dateTime.day}/${dateTime.year} at $hour:$minute $period';
  }

  Future<void> _exportAndSharePDF(List<QueryDocumentSnapshot> logs, int totalFeeds, int totalAlerts) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PDF Report...'), duration: Duration(seconds: 1)));
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return [
            // Styled Brand Header Banner
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('feedIT', style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFFED802A))),
                    pw.Text('Automated Hardware Log Report', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                  ],
                ),
                // Custom Styled Emblem Box Placeholder
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: const PdfColor.fromInt(0xFFFAF4EB),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text('🐾 Device Logs', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF38928A))),
                )
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 2, color: const PdfColor.fromInt(0xFF38928A)),
            pw.SizedBox(height: 14),
            
            pw.Text('Report Period: ${_isWeeklyView ? "Last 7 Days" : "Last 30 Days"}', style: const pw.TextStyle(fontSize: 12)),
            pw.Text('Generated on: ${_formatTimestamp(Timestamp.now())}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey600)),
            pw.SizedBox(height: 24),
            
            pw.Text('Live Event Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF1E272C))),
            pw.SizedBox(height: 8),
            
            // Structured Stats Grid Table Box
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: const PdfColor.fromInt(0xFFFAF4EB),
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Column(
                children: [
                  _buildPdfStatRow('Total Manual Feedings Dispensed:', '$totalFeeds meals'),
                  pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 4), child: pw.Divider(color: PdfColors.grey300)),
                  _buildPdfStatRow('Water "Empty" Alerts Triggered:', '$totalAlerts alerts'),
                ],
              ),
            ),
            
            pw.SizedBox(height: 24),
            pw.Text('Detailed Feeding Timeline', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF1E272C))),
            pw.SizedBox(height: 8),
            
            // Event List Elements
            ...logs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final timeString = data['timestamp'] != null ? _formatTimestamp(data['timestamp']) : 'Unknown time';
              final type = data['type'] ?? 'Unknown Event';
              
              return pw.Container(
                margin: const pw.EdgeInsets.symmetric(vertical: 3),
                padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(timeString, style: const pw.TextStyle(fontSize: 11)),
                    pw.Text(type, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2C3E50))),
                  ],
                ),
              );
            }),

            pw.SizedBox(height: 36),
            pw.Divider(thickness: 1, color: PdfColors.grey400),
            pw.SizedBox(height: 10),
            
            // System Note Section
            pw.Text('System Note:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
            pw.Text('This data logs feeding actions pulled directly from the ESP32 hardware via Firebase IoT framework.', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
            
            pw.SizedBox(height: 24),
            // ---> DEVELOPER PROJECT TEAM CREDITS BASE FOOTER <---
            pw.Container(
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: const PdfColor.fromInt(0xFFEDC45A), width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  pw.Text('Core Engineering & Design Team', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF38928A))),
                  pw.SizedBox(height: 4),
                  pw.Text('Ann Margarette • Mary Ann • Samantha Heart • Ashanti Louise', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
                ],
              ),
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'feedIT_ESP32_Log.pdf');
  }

  pw.Widget _buildPdfStatRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 12)),
        pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2C3E50))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('feed_logs').orderBy('timestamp', descending: true).limit(100).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final logs = snapshot.data?.docs ?? [];

          int totalFeeds = 0;
          int totalAlerts = 0;
          
          List<int> weeklyFeeds = List.filled(7, 0);
          List<int> weeklyAlerts = List.filled(7, 0);
          List<int> monthlyFeeds = List.filled(4, 0);
          List<int> monthlyAlerts = List.filled(4, 0);

          for (var doc in logs) {
            final data = doc.data() as Map<String, dynamic>;
            final type = data['type'] ?? '';
            final ts = data['timestamp'] as Timestamp?;
            
            if (ts != null) {
              DateTime date = ts.toDate();
              
              if (type == 'Manual Feed' || type == 'Automated Feed') {
                totalFeeds++;
                weeklyFeeds[date.weekday - 1]++;
                
                int weekOfMonth = ((date.day - 1) / 7).floor();
                if (weekOfMonth > 3) weekOfMonth = 3;
                monthlyFeeds[weekOfMonth]++;
              } 
              else if (type == 'Empty' || type.contains('Alert')) {
                totalAlerts++;
                weeklyAlerts[date.weekday - 1]++;
                
                int weekOfMonth = ((date.day - 1) / 7).floor();
                if (weekOfMonth > 3) weekOfMonth = 3;
                monthlyAlerts[weekOfMonth]++;
              }
            }
          }

          bool showWarning = totalAlerts > 2;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showWarning) ...[
                  Text('Sensor Event Alerts', style: AppTheme.headerStyle(size: 18)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.flatCardDecoration.copyWith(border: Border.all(color: theme.colorScheme.primary, width: 2)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.water_damage_rounded, color: theme.colorScheme.primary, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Frequent Empty Alerts', style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w900, color: theme.colorScheme.primary)),
                              const SizedBox(height: 4),
                              Text('The water bowl sensor has registered multiple "Empty" states recently. Ensure frequent refills.', style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w600, color: Colors.black87)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_isWeeklyView ? '7-Day Event Log' : '30-Day Event Log', style: AppTheme.bodyStyle(size: 15, weight: FontWeight.w900)),
                    Container(
                      padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          _buildChartToggleBtn('Weekly', _isWeeklyView, () => setState(() => _isWeeklyView = true)),
                          _buildChartToggleBtn('Monthly', !_isWeeklyView, () => setState(() => _isWeeklyView = false)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.flatCardDecoration,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildLegendIndicator('Feedings', theme.colorScheme.primary),
                          const SizedBox(width: 24),
                          _buildLegendIndicator('Water Alerts', theme.colorScheme.secondary),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_isWeeklyView ? '4+' : '20+', style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w800, color: Colors.grey)), const SizedBox(height: 22),
                              Text(_isWeeklyView ? '3' : '15', style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w800, color: Colors.grey)), const SizedBox(height: 22),
                              Text(_isWeeklyView ? '2' : '10', style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w800, color: Colors.grey)), const SizedBox(height: 22),
                              Text(_isWeeklyView ? '1' : '5', style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w800, color: Colors.grey)), const SizedBox(height: 22),
                              Text('0', style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w800, color: Colors.grey)), const SizedBox(height: 14),
                            ],
                          ),
                          const SizedBox(width: 12),
                          
                          Expanded(
                            child: SizedBox(
                              height: 140,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: _isWeeklyView
                                  ? [
                                      _buildBarColumn(theme, weeklyFeeds[0], weeklyAlerts[0], 'Mon'),
                                      _buildBarColumn(theme, weeklyFeeds[1], weeklyAlerts[1], 'Tue'),
                                      _buildBarColumn(theme, weeklyFeeds[2], weeklyAlerts[2], 'Wed'),
                                      _buildBarColumn(theme, weeklyFeeds[3], weeklyAlerts[3], 'Thu'),
                                      _buildBarColumn(theme, weeklyFeeds[4], weeklyAlerts[4], 'Fri'),
                                      _buildBarColumn(theme, weeklyFeeds[5], weeklyAlerts[5], 'Sat'),
                                      _buildBarColumn(theme, weeklyFeeds[6], weeklyAlerts[6], 'Sun'),
                                    ]
                                  : [
                                      _buildBarColumn(theme, monthlyFeeds[0], monthlyAlerts[0], 'W1', maxVal: 20),
                                      _buildBarColumn(theme, monthlyFeeds[1], monthlyAlerts[1], 'W2', maxVal: 20),
                                      _buildBarColumn(theme, monthlyFeeds[2], monthlyAlerts[2], 'W3', maxVal: 20),
                                      _buildBarColumn(theme, monthlyFeeds[3], monthlyAlerts[3], 'W4', maxVal: 20),
                                    ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('Live Summary Statistics', style: AppTheme.headerStyle(size: 18)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.flatCardDecoration,
                  child: Column(
                    children: [
                      _buildSummaryMetricsLine('Total Logged Feedings', '$totalFeeds'),
                      const Divider(height: 16, color: Color(0xFFF2F2F2)),
                      _buildSummaryMetricsLine('Water "Empty" Alerts', '$totalAlerts alerts'),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                Text('Recent ESP32 Logs', style: AppTheme.headerStyle(size: 18)),
                const SizedBox(height: 12),
                
                logs.isEmpty 
                  ? Container(
                      width: double.infinity, padding: const EdgeInsets.all(20), decoration: AppTheme.flatCardDecoration,
                      child: Text('No feeding logs found yet. Connect your ESP32!', textAlign: TextAlign.center, style: AppTheme.bodyStyle(size: 14, color: Colors.grey)),
                    )
                  // ---> CHANGED TO A BOX WITH FIXED DIMENSIONS RUNNING A SCROLLABLE LIST VIEW <---
                  : Container(
                      height: 320, 
                      decoration: AppTheme.flatCardDecoration,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(8),
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(), // Active scrolling logic
                          itemCount: logs.length, 
                          separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF2F2F2)),
                          itemBuilder: (context, index) {
                            final data = logs[index].data() as Map<String, dynamic>;
                            final type = data['type'] ?? 'Feed Event';
                            final timeString = data['timestamp'] != null ? _formatTimestamp(data['timestamp']) : 'Just now';

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(Icons.data_usage_rounded, color: theme.colorScheme.primary, size: 18)),
                              title: Text(type, style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w800)),
                              subtitle: Text(timeString, style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w600, color: Colors.grey.shade500)),
                            );
                          },
                        ),
                      ),
                    ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.secondary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), side: const BorderSide(color: Colors.black, width: 2), elevation: 0),
                    onPressed: () => _exportAndSharePDF(logs, totalFeeds, totalAlerts), 
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                    label: Text('Export Log Report (PDF)', style: AppTheme.bodyStyle(size: 14, weight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 32)
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildChartToggleBtn(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: isActive ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Text(label, style: AppTheme.bodyStyle(size: 11, weight: FontWeight.w900, color: isActive ? AppTheme.brandOrange : Colors.black54)),
      ),
    );
  }

  Widget _buildLegendIndicator(String label, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: AppTheme.bodyStyle(size: 12, weight: FontWeight.w800, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildBarColumn(ThemeData theme, int foodCount, int waterCount, String horizontalLabel, {int maxVal = 4}) {
    double foodHeightRatio = (foodCount / maxVal).clamp(0.0, 1.0);
    double waterHeightRatio = (waterCount / maxVal).clamp(0.0, 1.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(height: 100 * foodHeightRatio, width: _isWeeklyView ? 10 : 16, decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 4),
            Container(height: 100 * waterHeightRatio, width: _isWeeklyView ? 10 : 16, decoration: BoxDecoration(color: theme.colorScheme.secondary, borderRadius: BorderRadius.circular(4))),
          ],
        ),
        const SizedBox(height: 8),
        Text(horizontalLabel, style: AppTheme.bodyStyle(size: 10, weight: FontWeight.w900, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildSummaryMetricsLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w700, color: Colors.black54))),
        const SizedBox(width: 16),
        Text(value, style: AppTheme.bodyStyle(size: 13, weight: FontWeight.w900, color: const Color(0xFF1E272C))),
      ],
    );
  }
}