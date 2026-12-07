import 'package:equatable/equatable.dart';

class DriverTripSummaryEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DriverTripSummaryAction { toggleSearch, search, viewPodStatus, backHome }

class DriverTripSummaryActionEvent extends DriverTripSummaryEvent {
  DriverTripSummaryActionEvent(this.action, {this.value});

  final DriverTripSummaryAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
