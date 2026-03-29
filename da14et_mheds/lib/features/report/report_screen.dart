import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/database_helper.dart';
import '../mood/models/daily_log_model.dart';
import '../profile/profile_provider.dart';
import 'report_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final ReportService _service = ReportService();
  bool _loading = false;
  File? _generatedFile;

  Future<void> _generate(String period) async {
    final profile = context.read<ProfileProvider>().currentUser;
    if (profile == null) {
      return;
    }

    setState(() {
      _loading = true;
    });

    final List<DailyLog> logs = period == 'week'
        ? await DatabaseHelper.instance.getLast7DaysLogs()
        : await DatabaseHelper.instance.getLast30DaysLogs();

    final File file = await _service.generatePdfReport(
      user: profile,
      logs: logs,
      period: period,
    );

    if (mounted) {
      setState(() {
        _generatedFile = file;
        _loading = false;
      });
    }
  }

  Future<void> _share() async {
    final File? file = _generatedFile;
    if (file == null) {
      return;
    }
    await Share.shareXFiles(<XFile>[XFile(file.path)], text: 'DA14ET report');
  }

  Future<void> _download() async {
    final File? file = _generatedFile;
    if (file == null) {
      return;
    }

    final Directory? downloads = await _resolveDownloadsDirectory();
    if (downloads == null) {
      return;
    }

    final String target = p.join(downloads.path, p.basename(file.path));
    await file.copy(target);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved to $target')),
      );
    }
  }

  Future<Directory?> _resolveDownloadsDirectory() async {
    final Directory? downloadDir = await getDownloadsDirectory();
    if (downloadDir != null) {
      return downloadDir;
    }

    final Directory? external = await getExternalStorageDirectory();
    if (external == null) {
      return null;
    }

    final Directory downloads = Directory(p.join(external.path, 'Download'));
    if (!downloads.existsSync()) {
      downloads.createSync(recursive: true);
    }
    return downloads;
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Center'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            profile == null
                ? 'Complete onboarding to generate reports.'
                : 'Generate your progress report:',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: profile == null || _loading ? null : () => _generate('week'),
            child: const Text('Generate Weekly Report'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: profile == null || _loading ? null : () => _generate('month'),
            child: const Text('Generate Monthly Report'),
          ),
          if (_loading) ...<Widget>[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_generatedFile != null) ...<Widget>[
            const SizedBox(height: 16),
            SizedBox(
              height: 520,
              child: PdfPreview(
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                build: (_) => _generatedFile!.readAsBytes(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _share,
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _download,
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
