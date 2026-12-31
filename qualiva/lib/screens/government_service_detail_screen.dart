import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/government_service.dart';
import '../services/qualiva_store.dart';
import 'application_guide_screen.dart';

class GovernmentServiceDetailScreen extends StatelessWidget {
  const GovernmentServiceDetailScreen({
    super.key,
    required this.service,
    this.store,
  });

  final GovernmentService service;
  final QualivaStore? store;

  Color _categoryColor(String category) {
    return switch (category) {
      'Education' => AppColors.warning,
      'Employment' => AppColors.secondary,
      'Agriculture' => AppColors.primaryDark,
      'Healthcare' => AppColors.success,
      'Women Welfare' => const Color(0xFFDB2777),
      'Certificates' => AppColors.primary,
      'Housing' => AppColors.info,
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = _categoryColor(service.category);

    return Scaffold(
      appBar: AppBar(
        title: Text(service.id),
        actions: store == null
            ? null
            : <Widget>[
                ListenableBuilder(
                  listenable: store!,
                  builder: (BuildContext context, _) {
                    final bool saved = store!.isSchemeSaved(service.id);
                    return IconButton(
                      tooltip: saved ? 'Remove bookmark' : 'Bookmark scheme',
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: saved ? AppColors.primary : null,
                      ),
                      onPressed: () {
                        store!.toggleSavedScheme(service.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              saved
                                  ? 'Removed ${service.name} from saved schemes.'
                                  : 'Saved ${service.name} to bookmarks.',
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: accent.withOpacity(0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    service.category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  service.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${service.department} · ${service.processingTime}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            icon: Icons.info_outline_rounded,
            title: 'Purpose',
            child: Text(
              service.purpose,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.verified_user_outlined,
            title: 'Eligibility Requirements',
            child: _BulletList(items: service.eligibilityRequirements),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.description_outlined,
            title: 'Required Documents',
            child: _BulletList(items: service.requiredDocuments),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.how_to_reg_outlined,
            title: 'Application Information',
            child: Text(
              service.applicationInfo,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      ApplicationGuideScreen(service: service),
                ),
              );
            },
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Start Application Guide'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (String text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(
                      Icons.circle,
                      size: 6,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
