class TransporterTenderMockData {
  int? _statusCode;
  String? _message;
  String? _response;

  TransporterTenderMockData({int? statusCode, String? message, String? response})
    : _statusCode = statusCode,
      _message = message,
      _response = response;

  int? get statusCode => _statusCode;

  set statusCode(int? value) => _statusCode = value;

  String? get message => _message;

  set message(String? value) => _message = value;

  String? get response => _response;

  set response(String? value) => _response = value;

  factory TransporterTenderMockData.fromJson(Map<String, dynamic> json) {
    return TransporterTenderMockData(
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      response: json['response'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': _statusCode,
    'message': _message,
    'response': _response,
  };
}
