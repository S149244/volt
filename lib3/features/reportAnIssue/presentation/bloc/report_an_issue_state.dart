class ReportAnIssueState {
  const ReportAnIssueState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.incidentDateTime = '',
    this.location = '',
    this.description = '',
    this.photoCaptured = false,
    this.submitted = false,
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final String incidentDateTime;
  final String location;
  final String description;
  final bool photoCaptured;
  final bool submitted;

  ReportAnIssueState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    String? incidentDateTime,
    String? location,
    String? description,
    bool? photoCaptured,
    bool? submitted,
  }) {
    return ReportAnIssueState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      incidentDateTime: incidentDateTime ?? this.incidentDateTime,
      location: location ?? this.location,
      description: description ?? this.description,
      photoCaptured: photoCaptured ?? this.photoCaptured,
      submitted: submitted ?? this.submitted,
    );
  }
}
