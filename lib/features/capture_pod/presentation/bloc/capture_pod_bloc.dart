import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_event.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_state.dart';
import 'package:volt/features/capture_pod/repository/capture_pod_repo.dart';

class CapturePodBloc extends Bloc<CapturePodEvent, CapturePodState> {
  CapturePodBloc({
    required this.repository,
    CapturePodState initialState = const CapturePodState(),
  }) : super(initialState) {
    on<CapturePodActionEvent>(_onAction);
  }

  final CapturePodRepo repository;

  Future<void> _onAction(
    CapturePodActionEvent event,
    Emitter<CapturePodState> emit,
  ) async {
    switch (event.action) {
      case CapturePodAction.selectElectronicMode:
        emit(
          state.copyWith(
            submissionMode: 'Electronic POD',
            signatureCaptured: false,
            clearSignatureImage: true,
            photoCaptured: false,
            clearEvidenceUri: true,
            physicalPodUploaded: false,
            clearMessage: true,
            isSubmitted: false,
          ),
        );
      case CapturePodAction.selectSignedPhysicalMode:
        emit(
          state.copyWith(
            submissionMode: 'Signed Physical POD Upload',
            signatureCaptured: false,
            clearSignatureImage: true,
            photoCaptured: false,
            clearEvidenceUri: true,
            physicalPodUploaded: false,
            clearMessage: true,
            isSubmitted: false,
          ),
        );
      case CapturePodAction.updateFormField:
        final value = event.fieldValue;
        if (value == null) return;
        emit(_updateField(state, event.fieldName, value));
      case CapturePodAction.captureSignature:
        final signatureImage = event.signatureImage;
        if (signatureImage == null || signatureImage.isEmpty) {
          emit(state.copyWith(message: 'Draw a signature before capturing.'));
          return;
        }
        emit(
          state.copyWith(
            signatureImage: signatureImage,
            signatureCaptured: true,
            clearMessage: true,
          ),
        );
      case CapturePodAction.clearSignature:
        emit(
          state.copyWith(
            signatureCaptured: false,
            clearSignatureImage: true,
            clearMessage: true,
          ),
        );
      case CapturePodAction.capturePhoto:
        final evidenceUri = event.fieldValue;
        if (evidenceUri == null || evidenceUri.isEmpty) {
          emit(state.copyWith(message: 'Select an evidence file first.'));
          return;
        }
        emit(
          state.copyWith(
            photoCaptured: true,
            evidenceUri: evidenceUri,
            clearMessage: true,
          ),
        );
      case CapturePodAction.attachPhysicalPod:
        emit(state.copyWith(physicalPodUploaded: true, clearMessage: true));
      case CapturePodAction.submitPod:
        if (state.submissionMode == 'Electronic POD' &&
            !state.signatureCaptured) {
          emit(
            state.copyWith(
              message: 'Capture the receiver signature before submitting.',
            ),
          );
          return;
        }
        if (state.submissionMode == 'Signed Physical POD Upload' &&
            !state.physicalPodUploaded) {
          emit(
            state.copyWith(
              message: 'Upload the signed physical POD before submitting.',
            ),
          );
          return;
        }
        emit(state.copyWith(isLoading: true, clearMessage: true));
        await Future<void>.delayed(const Duration(milliseconds: 800));
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              isSubmitted: true,
              message: 'POD submitted successfully.',
            ),
          );
        }
      case CapturePodAction.backToTrip:
        emit(state.copyWith(message: 'DONE'));
    }
  }

  CapturePodState _updateField(
    CapturePodState state,
    String? field,
    String value,
  ) {
    return switch (field) {
      'receivedQuantity' => state.copyWith(
        receivedQuantity: value,
        clearMessage: true,
      ),
      'discrepancyType' => state.copyWith(
        discrepancyType: value,
        clearMessage: true,
      ),
      'affectedQuantity' => state.copyWith(
        affectedQuantity: value,
        clearMessage: true,
      ),
      'skuRemarks' => state.copyWith(skuRemarks: value, clearMessage: true),
      'receiverName' => state.copyWith(receiverName: value, clearMessage: true),
      'receiverContact' => state.copyWith(
        receiverContact: value,
        clearMessage: true,
      ),
      _ => state,
    };
  }
}
