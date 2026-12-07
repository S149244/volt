import 'package:volt/features/gateIn/presentation/bloc/gate_in_state.dart';

class GateInWeighbridgeReadings {
  const GateInWeighbridgeReadings({
    required this.tareWeight,
    required this.grossWeight,
    required this.capturedAt,
  });

  final String tareWeight;
  final String grossWeight;
  final String capturedAt;
}

class GateInRepo {
  Future<void> refreshTasks() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  Future<GateInProgress> refreshStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return GateInProgress.acknowledged;
  }

  Future<GateInWeighbridgeReadings> refreshWeighbridgeReadings() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return const GateInWeighbridgeReadings(
      tareWeight: '8420',
      grossWeight: '10580',
      capturedAt: '13 Nov 2026, 08:42 IST',
    );
  }

  Future<void> submitGateIn() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }
}
