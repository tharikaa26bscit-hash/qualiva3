class ProjectSummary {
  const ProjectSummary({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.passed,
    required this.failed,
  });

  final int total;
  final int pending;
  final int inProgress;
  final int passed;
  final int failed;

  double get passRate {
    final int completed = passed + failed;
    if (completed == 0) {
      return 0;
    }
    return (passed / completed) * 100;
  }
}
