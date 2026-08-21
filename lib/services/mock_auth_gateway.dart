import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_gateway.dart';

class MockAuthGateway implements AuthGateway {
  static const _cachedUserIdKey = 'mock_auth_user_id';
  static const _cachedPhoneNumberKey = 'mock_auth_phone_number';

  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _currentUser;
  String? _pendingPhoneNumber;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser?> restoreSession() async {
    final preferences = await SharedPreferences.getInstance();
    final userId = preferences.getString(_cachedUserIdKey);
    final phoneNumber = preferences.getString(_cachedPhoneNumberKey);
    if (userId == null || phoneNumber == null || phoneNumber.isEmpty) {
      return null;
    }
    _currentUser = AuthUser(id: userId, phoneNumber: phoneNumber);
    return _currentUser;
  }

  @override
  Stream<AuthUser?> get authStateChanges => _authStateController.stream;

  @override
  Future<void> requestOtp(String phoneNumber) async {
    _pendingPhoneNumber = phoneNumber;
  }

  @override
  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String token,
  }) async {
    if (_pendingPhoneNumber != phoneNumber || token != '123456') {
      throw const AuthGatewayException(
          'The mock verification code is invalid.');
    }

    _currentUser = AuthUser(
      id: 'mock-user',
      phoneNumber: phoneNumber,
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_cachedUserIdKey, _currentUser!.id);
    await preferences.setString(
        _cachedPhoneNumberKey, _currentUser!.phoneNumber);
    _authStateController.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _pendingPhoneNumber = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_cachedUserIdKey);
    await preferences.remove(_cachedPhoneNumberKey);
    _authStateController.add(null);
  }

  Future<void> dispose() => _authStateController.close();
}
