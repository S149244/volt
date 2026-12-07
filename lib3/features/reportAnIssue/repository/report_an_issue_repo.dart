class ReportAnIssueRepo {
  final List<Map<String, String>> _submittedReports = [];

  List<Map<String, String>> get submittedReports =>
      List.unmodifiable(_submittedReports);

  bool isComplete({
    required String incidentDateTime,
    required String location,
    required String description,
    required bool photoCaptured,
  }) {
    return incidentDateTime.trim().isNotEmpty &&
        location.trim().isNotEmpty &&
        description.trim().isNotEmpty &&
        photoCaptured;
  }

  Future<void> submitReport({
    required String incidentDateTime,
    required String location,
    required String description,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _submittedReports.add({
      'incidentDateTime': incidentDateTime,
      'location': location,
      'description': description,
    });
  }
}
