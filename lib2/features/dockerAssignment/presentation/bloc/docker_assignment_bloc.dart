import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_event.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_state.dart';
import 'package:volt/features/dockerAssignment/repository/docker_assignment_repo.dart';

class DockerAssignmentBloc
    extends Bloc<DockerAssignmentEvent, DockerAssignmentState> {
  DockerAssignmentBloc({
    required this.repository,
    DockerAssignmentState initialState = const DockerAssignmentState(),
  }) : super(initialState) {
    on<DockerAssignmentActionEvent>(_onAction);
  }

  final DockerAssignmentRepo repository;

  Future<void> _onAction(
    DockerAssignmentActionEvent event,
    Emitter<DockerAssignmentState> emit,
  ) async {
    switch (event.action) {
      case DockerAssignmentAction.beginEditingFinalDock:
        if (state.progress != DockerArrivalProgress.ready ||
            state.isEditingFinalDock) {
          return;
        }
        emit(
          state.copyWith(
            isEditingFinalDock: true,
            finalDockBeforeEdit: state.finalDockNumber,
          ),
        );
      case DockerAssignmentAction.updateFinalDock:
        emit(state.copyWith(finalDockNumber: event.value ?? ''));
      case DockerAssignmentAction.clearFinalDock:
        if (!state.isEditingFinalDock) return;
        emit(
          state.copyWith(
            finalDockNumber: '',
            finalDockInputRevision: state.finalDockInputRevision + 1,
          ),
        );
      case DockerAssignmentAction.finishEditingFinalDock:
        emit(
          state.copyWith(
            isEditingFinalDock: false,
            clearFinalDockBeforeEdit: true,
          ),
        );
      case DockerAssignmentAction.cancelEditingFinalDock:
        if (!state.isEditingFinalDock) return;
        emit(
          state.copyWith(
            finalDockNumber: state.finalDockBeforeEdit ?? state.finalDockNumber,
            isEditingFinalDock: false,
            clearFinalDockBeforeEdit: true,
            finalDockInputRevision: state.finalDockInputRevision + 1,
          ),
        );
      case DockerAssignmentAction.useOriginalDock:
        if (!state.dockAssignmentAvailable ||
            state.progress != DockerArrivalProgress.ready) {
          return;
        }
        emit(
          state.copyWith(
            finalDockNumber: state.originalDockNumber,
            isEditingFinalDock: false,
            clearFinalDockBeforeEdit: true,
            finalDockInputRevision: state.finalDockInputRevision + 1,
          ),
        );
      case DockerAssignmentAction.selectOverrideReason:
        emit(state.copyWith(overrideReason: event.value ?? ''));
      case DockerAssignmentAction.recordDockArrival:
        if (!state.canRecordDockArrival) return;
        if (state.requiresOverride) {
          emit(state.copyWith(page: DockerAssignmentPage.overrideConfirmation));
          return;
        }
        await _submitArrival(emit);
      case DockerAssignmentAction.confirmDockOverrideAndRecord:
        if (!state.canConfirmOverride) return;
        await _submitArrival(emit);
      case DockerAssignmentAction.cancelOverride:
        emit(state.copyWith(page: DockerAssignmentPage.assignment));
      case DockerAssignmentAction.assignmentUnavailable:
        emit(state.copyWith(dockAssignmentAvailable: false));
      case DockerAssignmentAction.refreshAssignment:
        if (state.progress != DockerArrivalProgress.assignmentPending) return;
        emit(state.copyWith(isLoading: true));
        await repository.refreshAssignment();
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              progress: DockerArrivalProgress.arrivalPending,
            ),
          );
        }
      case DockerAssignmentAction.refreshArrivalStatus:
        if (state.progress != DockerArrivalProgress.arrivalPending) return;
        emit(state.copyWith(isLoading: true));
        await repository.refreshArrivalStatus();
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              progress: DockerArrivalProgress.acknowledged,
            ),
          );
        }
      case DockerAssignmentAction.openDockSideInspection:
        if (state.progress != DockerArrivalProgress.acknowledged) return;
        emit(state.copyWith(page: DockerAssignmentPage.dockInspection));
      case DockerAssignmentAction.backToAssignment:
        emit(state.copyWith(page: DockerAssignmentPage.assignment));
      case DockerAssignmentAction.returnToAssignedWork:
        emit(state.copyWith(message: 'DONE'));
    }
  }

  Future<void> _submitArrival(Emitter<DockerAssignmentState> emit) async {
    emit(
      state.copyWith(
        page: DockerAssignmentPage.assignment,
        progress: DockerArrivalProgress.submitting,
        isEditingFinalDock: false,
        clearFinalDockBeforeEdit: true,
      ),
    );
    await repository.recordDockArrival();
    if (!emit.isDone) {
      emit(state.copyWith(progress: DockerArrivalProgress.arrivalPending));
    }
  }
}
