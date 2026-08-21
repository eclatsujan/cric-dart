class AuthUser {
  const AuthUser({required this.id, required this.phoneNumber});

  final String id;
  final String phoneNumber;
}

abstract interface class AuthGateway {
  AuthUser? get currentUser;

  Future<AuthUser?> restoreSession();

  Stream<AuthUser?> get authStateChanges;

  Future<void> requestOtp(String phoneNumber);

  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String token,
  });

  Future<void> signOut();
}

class AuthGatewayException implements Exception {
  const AuthGatewayException(this.message);

  final String message;

  @override
  String toString() => message;
}
