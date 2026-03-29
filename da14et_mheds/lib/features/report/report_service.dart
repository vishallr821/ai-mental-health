import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/data/wellness_data.dart';
import '../../core/database/database_helper.dart';
import '../../core/risk/risk_engine.dart';
import '../mood/models/daily_log_model.dart';
import '../profile/models/user_model.dart';

class ReportService {
  Future<File> generatePdfReport({
    required UserModel user,
    required List<DailyLog> logs,
    required String period,
  }) async {
    final pw.Document pdf = pw.Document();
    final DateFormat dateFormat = DateFormat('MMM d, y');

    final String generatedDate = dateFormat.format(DateTime.now());
    final String periodLabel = _periodLabel(logs, dateFormat);

    final DailyLog latest = logs.isNotEmpty
        ? logs.last
        : DailyLog(
            date: generatedDate,
            mood: 'neutral',
            createdAt: DateTime.now().toIso8601String(),
          );

    final RiskResult risk = RiskResult.fromScore(
      latest.riskScore ?? 0,
      suggestions: const <String>[],
    );

    final List<int> logIds = logs.map((DailyLog l) => l.id).whereType<int>().toList();
    final int completedWellness =
        await DatabaseHelper.instance.getCompletedWellnessCountForLogs(logIds);
    final List<String> topActivities =
        await DatabaseHelper.instance.getTopCompletedActivities(logIds);

    final List<String> topActivityTitles = topActivities
        .map((String id) => WellnessData.findById(id)?.title ?? id)
        .toList();

    final List<String> recommendations = _buildRecommendations(logs);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Text(
                'DA14ET - Mental Health Report',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text('User: ${user.name} (${user.age})'),
              pw.Text('Report period: $periodLabel'),
              pw.Text('Generated: $generatedDate'),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromInt(risk.levelColor.toARGB32()),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Text('Current risk: ${risk.levelLabel}',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white)),
                    pw.Text('Risk score: ${latest.riskScore ?? 0}',
                        style: const pw.TextStyle(color: PdfColors.white)),
                    pw.Text(risk.alertMessage,
                        style: const pw.TextStyle(color: PdfColors.white)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Text('Mood trend (table view)',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              _moodTable(logs),
              pw.SizedBox(height: 14),
              pw.Text('Sleep pattern (table view)',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              _sleepTable(logs),
              pw.SizedBox(height: 14),
              pw.Text('Wellness Summary',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('Suggestions completed: $completedWellness'),
              pw.Text('Top 3 completed activities:'),
              for (final String item in topActivityTitles)
                pw.Bullet(text: item),
              pw.SizedBox(height: 14),
              pw.Text('Recommendations',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              for (final String item in recommendations.take(5)) pw.Bullet(text: item),
            ],
          );
        },
      ),
    );

    final Directory outputDir = await getTemporaryDirectory();
    final String fileName =
        'da14et_${period}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final File file = File(p.join(outputDir.path, fileName));
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.Widget _moodTable(List<DailyLog> logs) {
    if (logs.isEmpty) {
      return pw.Text('No data available');
    }
    return pw.TableHelper.fromTextArray(
      headers: const <String>['Date', 'Mood', 'Risk'],
      data: logs
          .map((DailyLog l) => <String>[l.date, l.mood, l.riskLevel ?? '-'])
          .toList(),
    );
  }

  pw.Widget _sleepTable(List<DailyLog> logs) {
    if (logs.isEmpty) {
      return pw.Text('No data available');
    }
    return pw.TableHelper.fromTextArray(
      headers: const <String>['Date', 'Sleep (h)', 'Screen (h)'],
      data: logs
          .map((DailyLog l) => <String>[
                l.date,
                (l.sleepHours ?? 0).toStringAsFixed(1),
                (l.screenTimeHours ?? 0).toStringAsFixed(1),
              ])
          .toList(),
    );
  }

  String _periodLabel(List<DailyLog> logs, DateFormat format) {
    if (logs.isEmpty) {
      return 'No data';
    }
    final DateTime start = DateTime.tryParse(logs.first.date) ?? DateTime.now();
    final DateTime end = DateTime.tryParse(logs.last.date) ?? DateTime.now();
    return '${format.format(start)}-${format.format(end)}';
  }

  List<String> _buildRecommendations(List<DailyLog> logs) {
    if (logs.isEmpty) {
      return const <String>[
        'Start daily check-ins to unlock personalized trends.',
        'Track sleep and screen time consistently.',
        'Add one short mindfulness activity each day.',
        'Reach out socially at least once daily.',
        'Review your weekly report for patterns.',
      ];
    }

    final double avgSleep = DatabaseHelper.instance.getAverageSleep(logs);
    final String mood = DatabaseHelper.instance.getDominantMood(logs);

    final List<String> items = <String>[];
    if (avgSleep < 7) {
      items.add('Increase nightly sleep toward 7-9 hours with a fixed bedtime.');
    } else {
      items.add('Maintain your current sleep routine for emotional stability.');
    }

    if (mood == 'sad' || mood == 'stressed') {
      items.add('Schedule daily mood reset breaks like walks or breathing exercises.');
      items.add('Reduce overload by splitting tasks into smaller blocks.');
    } else {
      items.add('Continue habits that support your positive mood state.');
    }

    items.add('Limit late-night screen exposure and add offline breaks.');
    items.add('Keep social contact frequent through quick check-ins or calls.');
    items.add('Mark wellness suggestions as completed to reinforce consistency.');

    return items;
  }
}
