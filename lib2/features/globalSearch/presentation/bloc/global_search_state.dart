class GlobalSearchState {
  final bool isLoading;
  final String? message;

  const GlobalSearchState({this.isLoading = false, this.message});

  GlobalSearchState copyWith({bool? isLoading, String? message}) {
    return GlobalSearchState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
    );
  }
}
