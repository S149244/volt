import 'package:equatable/equatable.dart';

class LiveTrackingEvent extends Equatable {
  const LiveTrackingEvent();

  @override
  List<Object?> get props => [];
}

class ToggleLiveTrackingSearch extends LiveTrackingEvent {
  const ToggleLiveTrackingSearch(this.showSearch);

  final bool showSearch;

  @override
  List<Object?> get props => [showSearch];
}

class SearchLiveTracking extends LiveTrackingEvent {
  const SearchLiveTracking(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class RefreshLiveTracking extends LiveTrackingEvent {
  const RefreshLiveTracking();
}
