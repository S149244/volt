import 'package:equatable/equatable.dart';

class GlobalSearchEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class onTapSearchEvent extends GlobalSearchEvent {
  int taskId;
  List<String> searchListResponse;
  onTapSearchEvent(this.taskId, this.searchListResponse);
}