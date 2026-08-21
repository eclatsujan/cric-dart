# Mobile Auth App

A Flutter mobile application with phone number authentication and OTP verification.

## Features

- 📱 Mobile number login
- 🔐 OTP verification system
- 💾 Persistent authentication state
- 🎨 Modern Material Design UI
- 🔄 State management with Provider

## Project Structure

```
lib/
├── main.dart              # App entry point
├── services/
│   └── auth_service.dart  # Authentication logic and state
└── screens/
    ├── login_screen.dart  # Mobile number input
    ├── otp_screen.dart    # OTP verification
    └── home_screen.dart   # Home screen after login
```

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / Xcode (for mobile development)

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

## How It Works

1. **Login Screen**: User enters their mobile number
2. **OTP Generation**: System generates a 6-digit OTP (printed in console for testing)
3. **OTP Verification**: User enters the OTP to verify
4. **Home Screen**: After successful verification, user accesses the home screen
5. **Persistent Session**: Authentication state is saved using SharedPreferences

## Dependencies

- `provider` - State management
- `shared_preferences` - Persistent storage
- `http` - API calls (for future integration)

## Testing

For testing purposes, the OTP is printed in the debug console. In a production app, this would be sent via SMS API.

**Check the debug console after entering your phone number to see the generated OTP.**

## Cloudflare Pages deployment

The Flutter web application is deployed to Cloudflare Pages by
`.github/workflows/deploy-web.yml`. Pull requests run analysis, tests, and a
production-configured web build. Pushes to `main` deploy `build/web` after all
checks pass.

Configure these GitHub Actions values before enabling production deployment:

- Repository/environment variables: `SUPABASE_URL`,
  `SUPABASE_PUBLISHABLE_KEY`, and `CLOUDFLARE_PAGES_PROJECT`.
- Repository/environment secrets: `CLOUDFLARE_API_TOKEN` and
  `CLOUDFLARE_ACCOUNT_ID`.

The Supabase URL and publishable key are browser-visible configuration, not
privileged credentials. Never add service-role keys, database passwords, SMS
provider secrets, or populated `.env` files to the repository.

## Future Enhancements

- [ ] Integrate real SMS API (Twilio, Firebase Auth, etc.)
- [ ] Add phone number validation
- [ ] Implement rate limiting for OTP requests
- [ ] Add biometric authentication
- [ ] Enhanced error handling

## Notes

⚠️ **Important**: This is a demo implementation. For production use:
- Implement server-side OTP generation and validation
- Use secure SMS gateway services
- Add proper error handling and retry logic
- Implement rate limiting and security measures
