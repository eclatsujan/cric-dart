import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'auth_gateway.dart';

class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway(
    this._client, {
    required String supabaseUrl,
    required String publishableKey,
  })
      : _otpUrl = Uri.parse(
          '${supabaseUrl.replaceFirst(RegExp(r'/$', multiLine: true), '')}/auth/v1/otp',
        ),
        _publishableKey = publishableKey;

  final SupabaseClient _client;
  final Uri _otpUrl;
  final String _publishableKey;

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
      final response = await http.post(
        _otpUrl,
        headers: {
          ..._client.headers,
          'apikey': _publishableKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'phone': phoneNumber}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final body = jsonDecode(response.body);
        final message = body is Map && body['msg'] is String
            ? body['msg'] as String
            : body is Map && body['message'] is String
                ? body['message'] as String
                : 'We could not send a verification code. Please try again.';
        throw AuthGatewayException(message);
      }
    } on AuthException catch (error) {
      throw AuthGatewayException(error.message);
    } on AuthGatewayException {
      rethrow;
    } on FormatException {
      throw const AuthGatewayException(
        'We could not send a verification code. Please try again.',
      );
    } on http.ClientException {
      throw const AuthGatewayException(
        'We could not send a verification code. Please try again.',
      );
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
