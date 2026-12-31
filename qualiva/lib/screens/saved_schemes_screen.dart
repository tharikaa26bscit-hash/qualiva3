import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/government_service.dart';
import '../services/qualiva_store.dart';
import '../widgets/empty_state.dart';
import 'government_service_detail_screen.dart';

class SavedSchemesScreen extends StatelessWidget {
  const SavedSchemesScreen({
    super.key,
    required this.store,
  });

  final QualivaStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, _) {
        final List<GovernmentService> saved = store.savedSchemes;

        return Scaffold(
          appBar: AppBar(title: const Text('Saved Schemes')),
          body: saved.isEmpty
              ? const EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'No saved schemes yet',
                  message:
                      'Tap the bookmark icon on any government scheme to save it here for quick access.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: saved.length,
                  itemBuilder: (BuildContext context, int index) {
                    final GovernmentService service = saved[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.bookmark_rounded,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        title: Text(
                          service.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${service.category} · ${service.department}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove bookmark',
                          icon: const Icon(Icons.bookmark_remove_outlined),
                          onPressed: () => store.toggleSavedScheme(service.id),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  GovernmentServiceDetailScreen(
                                service: service,
                                store: store,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
