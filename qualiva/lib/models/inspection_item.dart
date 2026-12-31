enum InspectionStatus {
  pending('Pending'),
  inProgress('In Progress'),
  passed('Passed'),
  failed('Failed');

  const InspectionStatus(this.label);
  final String label;
}

class ChecklistTask {
  ChecklistTask({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  bool isDone;

  ChecklistTask copyWith({
    String? id,
    String? title,
    bool? isDone,
  }) {
    return ChecklistTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}

class InspectionItem {
  InspectionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.priority,
    required this.assignee,
    required this.location,
    required this.notes,
    required this.status,
    required this.updatedAt,
    required this.tasks,
  });

  final String id;
  final String title;
  final String category;
  final String priority;
  final String assignee;
  final String location;
  final String notes;
  final InspectionStatus status;
  final DateTime updatedAt;
  final List<ChecklistTask> tasks;

  double get completionRatio {
    if (tasks.isEmpty) {
      return status == InspectionStatus.passed ? 1.0 : 0.0;
    }
    final int done = tasks.where((ChecklistTask t) => t.isDone).length;
    return done / tasks.length;
  }

  int get completedTaskCount =>
      tasks.where((ChecklistTask t) => t.isDone).length;

  InspectionItem copyWith({
    String? id,
    String? title,
    String? category,
    String? priority,
    String? assignee,
    String? location,
    String? notes,
    InspectionStatus? status,
    DateTime? updatedAt,
    List<ChecklistTask>? tasks,
  }) {
    return InspectionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      assignee: assignee ?? this.assignee,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      tasks: tasks ?? this.tasks,
    );
  }
}
