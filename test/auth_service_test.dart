import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_auth_app/services/auth_service.dart';
import 'package:mobile_auth_app/services/mock_auth_gateway.dart';

void main() {
  test('mock gateway requires a valid international phone number', () async {
    final service = AuthService(gateway: MockAuthGateway());

    expect(await service.sendOtp('0412345678'), isFalse);
    expect(service.errorMessage, contains('country code'));

    service.dispose();
  });

  test('mock gateway verifies the deterministic local code', () async {
    final service = AuthService(gateway: MockAuthGateway());

    expect(await service.sendOtp('+61412345678'), isTrue);
    expect(await service.verifyOtp('000000'), isFalse);
    expect(service.isAuthenticated, isFalse);
    expect(await service.verifyOtp('123456'), isTrue);
    expect(service.isAuthenticated, isTrue);
    expect(service.phoneNumber, '+61412345678');

    service.dispose();
  });
}
