import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class CapturePodEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum CapturePodAction {
  selectElectronicMode,
  selectSignedPhysicalMode,
  updateFormField,
  captureSignature,
  clearSignature,
  capturePhoto,
  attachPhysicalPod,
  submitPod,
  backToTrip,
}

class CapturePodActionEvent extends CapturePodEvent {
  CapturePodActionEvent(
    this.action, {
    this.fieldName,
    this.fieldValue,
    this.signatureImage,
  });

  final CapturePodAction action;
  final String? fieldName;
  final String? fieldValue;
  final Uint8List? signatureImage;

  @override
  List<Object> get props => [action, ?fieldName, ?fieldValue, ?signatureImage];
}
