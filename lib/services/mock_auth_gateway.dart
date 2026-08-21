import 'dart:async';

import 'auth_gateway.dart';

class MockAuthGateway implements AuthGateway {
  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _currentUser;
  String? _pendingPhoneNumber;

  @override
  AuthUser? get currentUser => _currentUser;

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
      id: 'mock-${phoneNumber.replaceAll(RegExp(r'[^0-9]'), '')}',
      phoneNumber: phoneNumber,
    );
    _authStateController.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _pendingPhoneNumber = null;
    _authStateController.add(null);
  }

  Future<void> dispose() => _authStateController.close();
}
