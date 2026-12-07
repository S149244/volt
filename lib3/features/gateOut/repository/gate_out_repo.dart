import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';

class GateOutWeighbridgeReadings {
  const GateOutWeighbridgeReadings({
    required this.tareWeight,
    required this.tareCapturedAt,
    required this.grossWeight,
    required this.grossCapturedAt,
  });

  final String tareWeight;
  final String tareCapturedAt;
  final String grossWeight;
  final String grossCapturedAt;
}

class GateOutRepo {
  Future<void> refreshTasks() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  Future<GateOutWeighbridgeReadings> refreshGrossReading() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return const GateOutWeighbridgeReadings(
      tareWeight: '8420',
      tareCapturedAt: '13 Nov 2026, 08:42 IST',
      grossWeight: '10580',
      grossCapturedAt: '13 Nov 2026, 11:10 IST',
    );
  }

  Future<GateOutValidationStatus> validatePhysicalQuantity(
    int physicalCases,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return physicalCases == 56
        ? GateOutValidationStatus.match
        : GateOutValidationStatus.mismatch;
  }

  Future<void> refreshAuthorizationStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }
}
