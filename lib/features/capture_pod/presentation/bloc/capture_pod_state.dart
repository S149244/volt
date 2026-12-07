import 'dart:typed_data';

class CapturePodState {
  const CapturePodState({
    this.isLoading = false,
    this.message,
    this.submissionMode,
    this.receivedQuantity = '',
    this.discrepancyType = 'None',
    this.affectedQuantity = '4',
    this.skuRemarks = '4 cases missing at delivery.',
    this.receiverName = 'Receiver entered by submitter',
    this.receiverContact = 'Masked receiver contact',
    this.signatureImage,
    this.signatureCaptured = false,
    this.photoCaptured = false,
    this.evidenceUri,
    this.physicalPodUploaded = false,
    this.isSubmitted = false,
  });

  final bool isLoading;
  final String? message;
  final String? submissionMode;
  final String receivedQuantity;
  final String discrepancyType;
  final String affectedQuantity;
  final String skuRemarks;
  final String receiverName;
  final String receiverContact;
  final Uint8List? signatureImage;
  final bool signatureCaptured;
  final bool photoCaptured;
  final String? evidenceUri;
  final bool physicalPodUploaded;
  final bool isSubmitted;

  CapturePodState copyWith({
    bool? isLoading,
    String? message,
    String? submissionMode,
    String? receivedQuantity,
    String? discrepancyType,
    String? affectedQuantity,
    String? skuRemarks,
    String? receiverName,
    String? receiverContact,
    Uint8List? signatureImage,
    bool? signatureCaptured,
    bool? photoCaptured,
    String? evidenceUri,
    bool? physicalPodUploaded,
    bool? isSubmitted,
    bool clearMode = false,
    bool clearMessage = false,
    bool clearSignatureImage = false,
    bool clearEvidenceUri = false,
  }) {
    return CapturePodState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      submissionMode: clearMode ? null : submissionMode ?? this.submissionMode,
      receivedQuantity: receivedQuantity ?? this.receivedQuantity,
      discrepancyType: discrepancyType ?? this.discrepancyType,
      affectedQuantity: affectedQuantity ?? this.affectedQuantity,
      skuRemarks: skuRemarks ?? this.skuRemarks,
      receiverName: receiverName ?? this.receiverName,
      receiverContact: receiverContact ?? this.receiverContact,
      signatureImage: clearSignatureImage
          ? null
          : signatureImage ?? this.signatureImage,
      signatureCaptured: signatureCaptured ?? this.signatureCaptured,
      photoCaptured: photoCaptured ?? this.photoCaptured,
      evidenceUri: clearEvidenceUri ? null : evidenceUri ?? this.evidenceUri,
      physicalPodUploaded: physicalPodUploaded ?? this.physicalPodUploaded,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}
