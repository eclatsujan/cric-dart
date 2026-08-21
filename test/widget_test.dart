import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_auth_app/main.dart';
import 'package:mobile_auth_app/services/auth_service.dart';
import 'package:mobile_auth_app/services/mock_auth_gateway.dart';

void main() {
  testWidgets('mock user can verify a phone number',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthService(gateway: MockAuthGateway()),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter your mobile number'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '+61412345678');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Enter verification code'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text('+61412345678'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Clubs'), findsOneWidget);
    expect(find.text('Fixtures'), findsOneWidget);
  });
}
