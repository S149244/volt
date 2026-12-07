import 'package:equatable/equatable.dart';

class ProfileAndSearchEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class onTapSearchEvent extends ProfileAndSearchEvent {
  int taskId;
  List<String> searchListResponse;
  onTapSearchEvent(this.taskId, this.searchListResponse);
}