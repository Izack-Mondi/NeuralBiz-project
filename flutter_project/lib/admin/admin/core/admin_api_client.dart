import '../auth/admin_models.dart';

class AdminApiException implements Exception {
  const AdminApiException(
    this.message, {
    this.code = 'ADMIN_API_UNAVAILABLE',
    this.statusCode,
    this.isUnauthorized = false,
  });

  final String message;
  final String code;
  final int? statusCode;
  final bool isUnauthorized;

  String get technicalCode =>
      statusCode == null ? code : '$code · HTTP $statusCode';

  @override
  String toString() => message;
}

class AdminApiClient {
  Future<AdminLoginPayload> adminLogin({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      throw const AdminApiException(
        'Enter your admin email and password.',
        code: 'BAD_USER_INPUT',
      );
    }
    throw const AdminApiException(
      'Admin sign-in is not enabled on this NeuralBiz backend.',
      code: 'ADMIN_API_UNAVAILABLE',
    );
  }
}
