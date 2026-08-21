import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'auth_gateway.dart';

class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway(this._client);

  final SupabaseClient _client;

  @override
  AuthUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Future<AuthUser?> restoreSession() async => currentUser;

  @override
  Stream<AuthUser?> get authStateChanges => _client.auth.onAuthStateChange
      .map((state) => _mapUser(state.session?.user));

  @override
  Future<void> requestOtp(String phoneNumber) async {
    try {
      await _client.auth.signInWithOtp(phone: phoneNumber);
    } on AuthException catch (error) {
      throw AuthGatewayException(error.message);
    } catch (_) {
      throw const AuthGatewayException(
        'We could not send a verification code. Please try again.',
      );
    }
  }

  @override
  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String token,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        type: OtpType.sms,
        phone: phoneNumber,
        token: token,
      );
      final user = response.user ?? _client.auth.currentUser;
      if (user == null) {
        throw const AuthGatewayException(
          'Verification succeeded but no session was returned.',
        );
      }
      return _mapUser(user)!;
    } on AuthGatewayException {
      rethrow;
    } on AuthException catch (error) {
      throw AuthGatewayException(error.message);
    } catch (_) {
      throw const AuthGatewayException(
        'We could not verify the code. Please try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw AuthGatewayException(error.message);
    }
  }

  AuthUser? _mapUser(User? user) {
    if (user == null || user.phone == null || user.phone!.isEmpty) {
      return null;
    }
    return AuthUser(id: user.id, phoneNumber: user.phone!);
  }
}
