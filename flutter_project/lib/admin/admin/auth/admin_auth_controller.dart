import 'package:flutter/foundation.dart';

import '../core/admin_api_client.dart';
import '../core/admin_session_store.dart';
import 'admin_models.dart';

enum AdminAuthStatus { signedOut, signingIn, signedIn }

class AdminAuthController extends ChangeNotifier {
  AdminAuthController({required this._api, required this._store});

  final AdminApiClient _api;
  final AdminSessionStore _store;
  AdminAuthStatus _status = AdminAuthStatus.signedOut;
  String? _errorMessage;
  String? _errorCode;

  bool get isSigningIn => _status == AdminAuthStatus.signingIn;
  bool get isAdmin =>
      _status == AdminAuthStatus.signedIn &&
      (_store.admin?.hasAdminAccess ?? false);
  AdminUser? get admin => _store.admin;
  String? get errorMessage => _errorMessage;
  String? get errorCode => _errorCode;

  Future<bool> login(String email, String password) async {
    if (isSigningIn) return false;
    _status = AdminAuthStatus.signingIn;
    _errorMessage = null;
    _errorCode = null;
    notifyListeners();

    try {
      final payload = await _api.adminLogin(
        email: email.trim(),
        password: password,
      );
      if (payload.accessToken.isEmpty || !payload.admin.hasAdminAccess) {
        _setError(
          const AdminApiException(
            'This account does not have admin access.',
            code: 'FORBIDDEN',
          ),
        );
        return false;
      }
      _store.save(accessToken: payload.accessToken, admin: payload.admin);
      _status = AdminAuthStatus.signedIn;
      return true;
    } on AdminApiException catch (error) {
      _setError(error);
      return false;
    } finally {
      if (_status == AdminAuthStatus.signingIn) {
        _status = AdminAuthStatus.signedOut;
      }
      notifyListeners();
    }
  }

  void logout() {
    _clearSession();
    _status = AdminAuthStatus.signedOut;
    _errorMessage = null;
    _errorCode = null;
    notifyListeners();
  }

  void _setError(AdminApiException error) {
    _clearSession();
    _status = AdminAuthStatus.signedOut;
    _errorMessage = error.message;
    _errorCode = error.technicalCode;
  }

  void _clearSession() {
    _store.clear();
  }
}
