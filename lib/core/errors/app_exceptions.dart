class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DataParsingException extends AppException {
  const DataParsingException(super.message);
}
