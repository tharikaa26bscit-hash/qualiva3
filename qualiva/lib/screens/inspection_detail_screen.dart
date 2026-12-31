import 'package:flutter/material.dart';

import '../core/utils/date_formatter.dart';
import '../models/inspection_item.dart';
import '../services/qualiva_store.dart';

class InspectionDetailScreen extends StatelessWidget {
  const InspectionDetailScreen({
    super.key,
    required this.store,
    required this.inspectionId,
  });

  final QualivaStore store;
  final String inspectionId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, _) {
        final InspectionItem? item = store.findById(inspectionId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Inspection')),
            body: const Center(child: Text('Inspection no longer exists.')),
          );
        }

        final ColorScheme scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(item.id),
            actions: <Widget>[
              IconButton(
                tooltip: 'Delete inspection',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  store.deleteInspection(item.id);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                item.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Chip(label: Text(item.category)),
                  Chip(label: Text('${item.priority} Priority')),
                  Chip(label: Text(DateFormatter.shortDate(item.updatedAt))),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Status',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: InspectionStatus.values
                            .map(
                              (InspectionStatus status) => ChoiceChip(
                                label: Text(status.label),
                                selected: item.status == status,
                                onSelected: (_) =>
                                    store.updateStatus(item.id, status),
                              ),
                            )
                            .toList(),
                      ),
                      const Divider(height: 24),
                      _DetailRow(label: 'Assignee', value: item.assignee),
                      const SizedBox(height: 6),
                      _DetailRow(label: 'Location', value: item.location),
                      if (item.notes.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          item.notes,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Checklist (${item.completedTaskCount}/${item.tasks.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: item.tasks.isEmpty
                      ? const <Widget>[
                          Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No checklist items added.'),
                          ),
                        ]
                      : item.tasks
                          .map(
                            (ChecklistTask task) => CheckboxListTile(
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              value: task.isDone,
                              onChanged: (_) =>
                                  store.toggleTask(item.id, task.id),
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
