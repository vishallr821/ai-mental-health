import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PersistentAlertBanner extends StatelessWidget {
  const PersistentAlertBanner({
    super.key,
    required this.riskLevel,
    required this.onDismiss,
  });

  final String riskLevel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    if (riskLevel == 'high') {
      return _HighRiskBanner(onDismiss: onDismiss);
    }

    if (riskLevel == 'moderate') {
      return _ModerateBanner(onDismiss: onDismiss);
    }

    return const SizedBox.shrink();
  }
}

class _HighRiskBanner extends StatelessWidget {
  const _HighRiskBanner({required this.onDismiss});

  final VoidCallback onDismiss;

  Future<void> _callHelpline() async {
    final Uri uri = Uri.parse('tel:9152987821');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE57373)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            const Text('🚨', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'High risk detected today. Please consider immediate support.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: _callHelpline,
              child: const Text('Get Help'),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModerateBanner extends StatelessWidget {
  const _ModerateBanner({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: ListTile(
        leading: const Text('⚠️', style: TextStyle(fontSize: 20)),
        title: const Text(
          'Moderate risk today. Consider lighter workload and self-care.',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: IconButton(
          onPressed: onDismiss,
          icon: const Icon(Icons.close_rounded),
        ),
      ),
    );
  }
}
