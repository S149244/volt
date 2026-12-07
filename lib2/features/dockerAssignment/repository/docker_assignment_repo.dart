class DockerAssignmentRepo {
  Future<void> recordDockArrival() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  Future<void> refreshAssignment() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  Future<void> refreshArrivalStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }
}
