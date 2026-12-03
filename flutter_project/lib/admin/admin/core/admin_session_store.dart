import '../auth/admin_models.dart';

class AdminSessionStore {
  String? _accessToken;
  AdminUser? _admin;

  String? get accessToken => _accessToken;
  AdminUser? get admin => _admin;

  void save({required String accessToken, required AdminUser admin}) async {
    _accessToken = accessToken;
    _admin = admin;
  }

  void clear() {
    _accessToken = null;
    _admin = null;
  }
}
