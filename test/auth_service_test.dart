import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_auth_app/services/auth_service.dart';
import 'package:mobile_auth_app/services/mock_auth_gateway.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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

  test('restores the local session without another OTP', () async {
    final firstGateway = MockAuthGateway();
    final firstService = AuthService(gateway: firstGateway);
    await firstService.sendOtp('+61412345678');
    expect(await firstService.verifyOtp('123456'), isTrue);
    firstService.dispose();
    await firstGateway.dispose();

    final restoredService = AuthService(gateway: MockAuthGateway());
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(restoredService.isAuthenticated, isTrue);
    expect(restoredService.phoneNumber, '+61412345678');
    restoredService.dispose();
  });

  test('logout clears the local cached session', () async {
    final gateway = MockAuthGateway();
    final service = AuthService(gateway: gateway);
    await service.sendOtp('+61412345678');
    await service.verifyOtp('123456');

    await service.logout();
    final restoredUser = await MockAuthGateway().restoreSession();

    expect(restoredUser, isNull);
    service.dispose();
    await gateway.dispose();
  });
}
