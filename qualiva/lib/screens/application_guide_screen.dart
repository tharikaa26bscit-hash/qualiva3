import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../models/government_service.dart';

class ApplicationGuideScreen extends StatefulWidget {
  const ApplicationGuideScreen({
    super.key,
    required this.service,
  });

  final GovernmentService service;

  @override
  State<ApplicationGuideScreen> createState() => _ApplicationGuideScreenState();
}

class _ApplicationGuideScreenState extends State<ApplicationGuideScreen> {
  final Set<int> _completedSteps = <int>{};

  late final List<({String title, String detail})> _steps =
      <({String title, String detail})>[
    (
      title: 'Verify Your Eligibility',
      detail:
          'Confirm you meet all eligibility criteria listed for ${widget.service.name}.',
    ),
    (
      title: 'Prepare Required Documents',
      detail:
          'Gather clear digital copies (PDF/JPG) of all ${widget.service.requiredDocuments.length} required documents.',
    ),
    (
      title: 'Visit the Official Portal',
      detail:
          'Go to the official ${widget.service.department} website and register or log in with your citizen account.',
    ),
    (
      title: 'Fill & Submit the Application',
      detail:
          'Complete the online form carefully, upload your documents, and submit to receive your acknowledgement number.',
    ),
    (
      title: 'Track Application Status',
      detail:
          'Use your acknowledgement number to monitor verification. Estimated processing time: ${widget.service.processingTime}.',
    ),
  ];

  String get _portalUrl {
    final String slug = widget.service.department
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '');
    return 'https://$slug.gov.in';
  }

  void _copyUrl() {
    Clipboard.setData(ClipboardData(text: _portalUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $_portalUrl to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _completedSteps.length / _steps.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Application Guide')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.service.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Step-by-step application procedure · ${widget.service.processingTime}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_completedSteps.length} of ${_steps.length} steps completed',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Application Procedure',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _steps.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: CheckboxListTile(
                value: _completedSteps.contains(i),
                onChanged: (bool? checked) {
                  setState(() {
                    if (checked ?? false) {
                      _completedSteps.add(i);
                    } else {
                      _completedSteps.remove(i);
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.trailing,
                secondary: CircleAvatar(
                  backgroundColor: _completedSteps.contains(i)
                      ? AppColors.success
                      : AppColors.primarySoft,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _completedSteps.contains(i)
                          ? Colors.white
                          : AppColors.primaryDark,
                    ),
                  ),
                ),
                title: Text(
                  _steps[i].title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _steps[i].detail,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.language_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Official Website Information',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.service.department,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _portalUrl,
                    style: const TextStyle(
                      color: AppColors.info,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.service.applicationInfo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _copyUrl,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy Official Website URL'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
