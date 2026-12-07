import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_event.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_state.dart';
import 'package:volt/features/acceptIndents_assignedWork/repository/indent_assigned_work_repo.dart';

class IndentAssignedWorkBloc
    extends Bloc<IndentAssignedWorkEvent, IndentAssignedWorkState> {
  IndentAssignedWorkBloc({required this.repository})
    : super(const IndentAssignedWorkState()) {
    on<IndentAssignedWorkActionEvent>(_onAction);
  }

  final IndentAssignedWorkRepo repository;

  Future<void> _onAction(
    IndentAssignedWorkActionEvent event,
    Emitter<IndentAssignedWorkState> emit,
  ) async {
    switch (event.action) {
      case IndentAssignedWorkAction.openFilters:
        emit(state.copyWith(showFilters: true));
      case IndentAssignedWorkAction.selectFilter:
        final value = event.filterValue;
        if (value == null) {
          throw ArgumentError.value(
            value,
            'filterValue',
            'A filter value is required.',
          );
        }
        switch (event.filterName) {
          case 'plant':
            emit(state.copyWith(plant: value));
          case 'transporter':
            emit(state.copyWith(transporter: value));
          case 'shipment':
            emit(state.copyWith(shipment: value));
          case 'date':
            emit(state.copyWith(date: value));
          default:
            throw ArgumentError.value(
              event.filterName,
              'filterName',
              'Unsupported assigned-work filter.',
            );
        }
      case IndentAssignedWorkAction.applyFilters:
        emit(state.copyWith(showFilters: false, filtersApplied: true));
      case IndentAssignedWorkAction.backToOverview:
        emit(state.copyWith(message: 'DONE'));
      case IndentAssignedWorkAction.refreshStatus:
        emit(state.copyWith(isLoading: false));
    }
  }
}
