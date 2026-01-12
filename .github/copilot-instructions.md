# Flutter Mobile Authentication App

## Architecture Overview
This Flutter app uses Provider for state management with a single AuthService that manages authentication state across the app. The Consumer widget in main.dart automatically switches between LoginScreen and HomeScreen based on authentication status.

## Key Components
- **AuthService** (`lib/services/auth_service.dart`): ChangeNotifier that manages auth state, OTP generation/verification, and SharedPreferences persistence
- **LoginScreen** → **OtpScreen** → **HomeScreen**: Authentication flow with navigation handled by AuthService state changes
- **State Persistence**: Uses SharedPreferences to maintain login state across app restarts

## Development Workflow
- Run app: `flutter run`
- Install dependencies: `flutter pub get`
- Check setup: `flutter doctor`
- **Testing OTP**: Check debug console for generated 6-digit OTP after entering phone number

## Project Patterns
- State management via Provider pattern - wrap widgets with Consumer to react to AuthService changes
- Form validation using GlobalKey<FormState> in all input screens
- Async operations with loading states (setState for _isLoading flag)
- Navigator patterns: push for OTP screen, popUntil for clearing navigation stack after verification

## Important Notes
- OTP is printed to console (debugPrint) for testing - in production, integrate SMS API
- Authentication state automatically triggers UI updates via ChangeNotifier
- All screens use mounted checks before showing SnackBars after async operations
