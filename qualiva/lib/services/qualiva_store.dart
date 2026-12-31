import 'package:flutter/material.dart';

import '../models/government_service.dart';
import '../models/inspection_item.dart';
import '../models/project_summary.dart';

class QualivaStore extends ChangeNotifier {
  QualivaStore() {
    _inspections = _buildSeedData();
  }

  late List<InspectionItem> _inspections;
  final Set<String> _savedSchemeIds = <String>{};
  ThemeMode _themeMode = ThemeMode.system;

  List<InspectionItem> get inspections => List<InspectionItem>.unmodifiable(_inspections);
  ThemeMode get themeMode => _themeMode;

  bool isSchemeSaved(String schemeId) => _savedSchemeIds.contains(schemeId);

  List<GovernmentService> get savedSchemes => GovernmentService.catalog
      .where((GovernmentService s) => _savedSchemeIds.contains(s.id))
      .toList();

  void toggleSavedScheme(String schemeId) {
    if (!_savedSchemeIds.add(schemeId)) {
      _savedSchemeIds.remove(schemeId);
    }
    notifyListeners();
  }

  ProjectSummary get summary {
    int pending = 0;
    int inProgress = 0;
    int passed = 0;
    int failed = 0;
    for (final InspectionItem item in _inspections) {
      switch (item.status) {
        case InspectionStatus.pending:
          pending++;
        case InspectionStatus.inProgress:
          inProgress++;
        case InspectionStatus.passed:
          passed++;
        case InspectionStatus.failed:
          failed++;
      }
    }
    return ProjectSummary(
      total: _inspections.length,
      pending: pending,
      inProgress: inProgress,
      passed: passed,
      failed: failed,
    );
  }

  List<InspectionItem> filterInspections({
    String query = '',
    InspectionStatus? status,
  }) {
    final String normalized = query.trim().toLowerCase();
    return _inspections.where((InspectionItem item) {
      final bool matchesStatus = status == null || item.status == status;
      final bool matchesQuery = normalized.isEmpty ||
          item.title.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.assignee.toLowerCase().contains(normalized) ||
          item.location.toLowerCase().contains(normalized);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  InspectionItem? findById(String id) {
    for (final InspectionItem item in _inspections) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  void addInspection({
    required String title,
    required String category,
    required String priority,
    required String assignee,
    required String location,
    required String notes,
    required List<String> taskTitles,
  }) {
    final String id = 'QLV-${DateTime.now().millisecondsSinceEpoch}';
    final List<ChecklistTask> tasks = <ChecklistTask>[
      for (int i = 0; i < taskTitles.length; i++)
        ChecklistTask(
          id: '$id-task-$i',
          title: taskTitles[i],
        ),
    ];

    final InspectionItem newItem = InspectionItem(
      id: id,
      title: title,
      category: category,
      priority: priority,
      assignee: assignee,
      location: location,
      notes: notes,
      status: InspectionStatus.pending,
      updatedAt: DateTime.now(),
      tasks: tasks,
    );
    _inspections = <InspectionItem>[newItem, ..._inspections];
    notifyListeners();
  }

  void toggleTask(String inspectionId, String taskId) {
    _inspections = _inspections.map((InspectionItem item) {
      if (item.id != inspectionId) {
        return item;
      }
      final List<ChecklistTask> updatedTasks = item.tasks.map((ChecklistTask task) {
        if (task.id != taskId) {
          return task;
        }
        return task.copyWith(isDone: !task.isDone);
      }).toList();

      final bool allDone =
          updatedTasks.isNotEmpty && updatedTasks.every((ChecklistTask t) => t.isDone);
      final bool anyDone = updatedTasks.any((ChecklistTask t) => t.isDone);

      InspectionStatus nextStatus = item.status;
      if (allDone) {
        nextStatus = InspectionStatus.passed;
      } else if (anyDone && item.status == InspectionStatus.pending) {
        nextStatus = InspectionStatus.inProgress;
      }

      return item.copyWith(
        tasks: updatedTasks,
        status: nextStatus,
        updatedAt: DateTime.now(),
      );
    }).toList();
    notifyListeners();
  }

  void updateStatus(String inspectionId, InspectionStatus status) {
    _inspections = _inspections.map((InspectionItem item) {
      if (item.id != inspectionId) {
        return item;
      }
      return item.copyWith(status: status, updatedAt: DateTime.now());
    }).toList();
    notifyListeners();
  }

  void deleteInspection(String inspectionId) {
    _inspections =
        _inspections.where((InspectionItem item) => item.id != inspectionId).toList();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }

  void resetSampleData() {
    _inspections = _buildSeedData();
    notifyListeners();
  }

  List<InspectionItem> _buildSeedData() {
    final DateTime now = DateTime.now();
    return <InspectionItem>[
      InspectionItem(
        id: 'QLV-101',
        title: 'Packaging Line A Seal Check',
        category: 'Packaging',
        priority: 'High',
        assignee: 'Ananya Rao',
        location: 'Plant 1 · Bay 3',
        notes: 'Verify heat-seal integrity and barcode print contrast across 20 sample units.',
        status: InspectionStatus.inProgress,
        updatedAt: now.subtract(const Duration(minutes: 35)),
        tasks: <ChecklistTask>[
          ChecklistTask(id: 't1', title: 'Inspect heat-seal temperature log', isDone: true),
          ChecklistTask(id: 't2', title: 'Sample 20 pouches for air leaks', isDone: true),
          ChecklistTask(id: 't3', title: 'Scan batch barcode readability', isDone: false),
        ],
      ),
      InspectionItem(
        id: 'QLV-102',
        title: 'Warehouse Fire Safety Audit',
        category: 'Safety',
        priority: 'Critical',
        assignee: 'Karthik Nair',
        location: 'East Storage Wing',
        notes: 'Monthly compliance audit covering extinguishers, exits, and alarm panels.',
        status: InspectionStatus.passed,
        updatedAt: now.subtract(const Duration(hours: 4)),
        tasks: <ChecklistTask>[
          ChecklistTask(id: 't4', title: 'Check extinguisher pressure gauges', isDone: true),
          ChecklistTask(id: 't5', title: 'Verify emergency exits are unobstructed', isDone: true),
          ChecklistTask(id: 't6', title: 'Test corridor emergency lighting', isDone: true),
        ],
      ),
      InspectionItem(
        id: 'QLV-103',
        title: 'CNC Spindle Calibration',
        category: 'Equipment',
        priority: 'Medium',
        assignee: 'Meera Krishnan',
        location: 'Machining Zone B',
        notes: 'Run tolerance verification after scheduled bearing replacement.',
        status: InspectionStatus.pending,
        updatedAt: now.subtract(const Duration(days: 1)),
        tasks: <ChecklistTask>[
          ChecklistTask(id: 't7', title: 'Measure runout with dial indicator', isDone: false),
          ChecklistTask(id: 't8', title: 'Log vibration baseline readings', isDone: false),
        ],
      ),
      InspectionItem(
        id: 'QLV-104',
        title: 'Cold Chain Sensor Validation',
        category: 'Compliance',
        priority: 'High',
        assignee: 'Rahul Menon',
        location: 'Cold Room 2',
        notes: 'Alert triggered overnight: temperature spiked briefly above 8°C.',
        status: InspectionStatus.failed,
        updatedAt: now.subtract(const Duration(hours: 2)),
        tasks: <ChecklistTask>[
          ChecklistTask(id: 't9', title: 'Export 24h temperature log', isDone: true),
          ChecklistTask(id: 't10', title: 'Inspect door gasket seal', isDone: false),
          ChecklistTask(id: 't11', title: 'Replace backup battery module', isDone: false),
        ],
      ),
    ];
  }
}
