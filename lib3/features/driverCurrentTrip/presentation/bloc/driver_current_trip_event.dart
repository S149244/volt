import 'package:equatable/equatable.dart';

class DriverCurrentTripEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DriverCurrentTripAction { toggleSearch, search, viewActiveTrip }

class DriverCurrentTripActionEvent extends DriverCurrentTripEvent {
  DriverCurrentTripActionEvent(this.action, {this.query});

  final DriverCurrentTripAction action;
  final String? query;

  @override
  List<Object> get props => [action, ?query];
}
