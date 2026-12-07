class ProfileAndSearchState {
  final bool isLoading;
  final String? message;

  const ProfileAndSearchState({this.isLoading = false, this.message});

  ProfileAndSearchState copyWith({bool? isLoading, String? message}) {
    return ProfileAndSearchState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
    );
  }
}
