class QualityMismatchMockData {
  QualityMismatchMockData({this.statusCode, this.message, this.response});

  int? statusCode;
  String? message;
  String? response;

  factory QualityMismatchMockData.fromJson(Map<String, dynamic> json) {
    return QualityMismatchMockData(
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      response: json['response'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'message': message,
    'response': response,
  };
}
