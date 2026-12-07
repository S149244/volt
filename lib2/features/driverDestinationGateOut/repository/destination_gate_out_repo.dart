class DestinationGateOutRepo {
  Future<bool> validateSamplePin(String pin) async {
    return pin == '123456';
  }
}
