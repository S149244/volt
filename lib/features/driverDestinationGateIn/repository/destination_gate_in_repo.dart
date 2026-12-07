class DestinationGateInRepo {
  Future<bool> validatePin(String pin) async {
    return RegExp(r'^\d{4}$').hasMatch(pin);
  }
}
