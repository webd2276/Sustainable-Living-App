class AppException implements Exception {
  const AppException({
    required this.message,
    this.code = 'unknown',
    this.cause,
  });

  final String message;
  final String code;
  final Object? cause;

  @override
  String toString() => 'AppException($code): $message';
}
