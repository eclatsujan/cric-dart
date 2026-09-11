import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_gateway.dart';

enum AuthStatus { loading, signedOut, codeSent, authenticated }

class AuthService extends ChangeNotifier {
  AuthService({required AuthGateway gateway}) : _gateway = gateway {
    _authStateSubscription = _gateway.authStateChanges.listen(_handleUser);
    _initialize();
  }

  final AuthGateway _gateway;
  StreamSubscription<AuthUser?>? _authStateSubscription;
  AuthStatus _status = AuthStatus.loading;
  AuthUser? _user;
  String? _pendingPhoneNumber;
  String? _errorMessage;
  bool _otpRequestInFlight = false;
  bool _disposed = false;

  AuthStatus get status => _status;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;
  String? get phoneNumber => _user?.phoneNumber;
  String? get userId => _user?.id;
  String? get errorMessage => _errorMessage;
  String? get pendingPhoneNumber => _pendingPhoneNumber;

  Future<void> _initialize() async {
    try {
      final restoredUser = await _gateway.restoreSession();
      if (_disposed || _status != AuthStatus.loading) return;
      _handleUser(restoredUser ?? _gateway.currentUser);
    } catch (_) {
      if (_disposed || _status != AuthStatus.loading) return;
      _handleUser(_gateway.currentUser);
    }
  }

  Future<bool> sendOtp(String phoneNumber) async {
    final normalizedPhone = _normalizePhone(phoneNumber);
    if (normalizedPhone == null) {
      _setError('Enter a valid mobile number with country code.');
      return false;
    }

    _otpRequestInFlight = true;
    _errorMessage = null;
    try {
      await _gateway.requestOtp(normalizedPhone);
      _pendingPhoneNumber = normalizedPhone;
      _status = AuthStatus.codeSent;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on AuthGatewayException catch (error) {
      _setError(error.message);
      return false;
    } finally {
      _otpRequestInFlight = false;
    }
  }

  Future<bool> verifyOtp(String token) async {
    final phoneNumber = _pendingPhoneNumber;
    if (phoneNumber == null) {
      _setError('Request a verification code first.');
      return false;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(token)) {
      _setError('The verification code must be 6 digits.');
      return false;
    }

    _errorMessage = null;
    try {
      final user = await _gateway.verifyOtp(
        phoneNumber: phoneNumber,
        token: token,
      );
      _handleUser(user);
      return true;
    } on AuthGatewayException catch (error) {
      _status = AuthStatus.codeSent;
      _setError(error.message);
      return false;
    }
  }

  Future<bool> resendOtp() async {
    final phoneNumber = _pendingPhoneNumber;
    if (phoneNumber == null) {
      _setError('Request a verification code first.');
      return false;
    }
    return sendOtp(phoneNumber);
  }

  Future<void> logout() async {
    try {
      await _gateway.signOut();
      _pendingPhoneNumber = null;
      _handleUser(null);
    } on AuthGatewayException catch (error) {
      _setError(error.message);
    }
  }

  void _handleUser(AuthUser? user) {
    if (user == null &&
        (_status == AuthStatus.codeSent || _otpRequestInFlight)) {
      return;
    }
    _user = user;
    _status = user == null ? AuthStatus.signedOut : AuthStatus.authenticated;
    if (user != null) {
      _pendingPhoneNumber = null;
    }
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = _pendingPhoneNumber == null
        ? AuthStatus.signedOut
        : AuthStatus.codeSent;
    _errorMessage = message;
    notifyListeners();
  }

  String? _normalizePhone(String value) {
    final normalized = value.trim().replaceAll(RegExp(r'[\s()-]'), '');
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(normalized)) return null;
    return normalized;
  }

  @override
  void dispose() {
    _disposed = true;
    _authStateSubscription?.cancel();
    super.dispose();
  }
}
