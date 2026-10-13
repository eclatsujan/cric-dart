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

### Run Flutter web in Docker with host Chrome

Docker runs the Flutter web server; Chrome remains installed and running on
your host machine. Start the development server with:

```bash
docker compose up --build
```

Open [http://localhost:8080](http://localhost:8080) in host Chrome. The
default `AUTH_MODE=mock` needs no secrets and is suitable for local UI testing.
Stop it with `Ctrl-C`, or use `docker compose down` from another terminal.

To use a local `.env` file with Supabase's public browser configuration, set
`AUTH_MODE=supabase`, `APP_ENV=local`, `SUPABASE_URL`, and
`SUPABASE_PUBLISHABLE_KEY` in `.env` before starting Compose. You can change
the host port with `WEB_PORT=8081 docker compose up --build`.

Run checks inside the same image without starting the web server:

```bash
docker compose run --rm --no-deps flutter-web flutter analyze
docker compose run --rm --no-deps flutter-web flutter test
```

### Run a local Cloudflare Worker preview

To build the Flutter web bundle and serve it through Wrangler's local Worker
runtime, run:

```bash
bash scripts/deploy-web-local.sh
```

The preview is available at [http://127.0.0.1:8788](http://127.0.0.1:8788)
and defaults to mock authentication. Set `WEB_PORT` to change the port.

For local Supabase testing, load the public values from `.env` and run the
script with Supabase mode enabled:

```bash
set -a
. ./.env
set +a
AUTH_MODE=supabase APP_ENV=local bash scripts/deploy-web-local.sh
```

The first run may download Wrangler through `npx` or `bunx`. Node.js/npm or
Bun must be installed and available on `PATH`. Add the local preview URL to
the Supabase Auth redirect allowlist when testing browser OTP flows.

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

## Cloudflare Worker deployment

The Flutter web application is deployed to a Cloudflare Worker using Workers
Static Assets. `wrangler.toml` serves `build/web` and provides SPA fallback
routing. Pull requests run analysis, tests, and a production-configured web
build. Pushes to `main` deploy the Worker after all checks pass.

Configure these GitHub Actions values before enabling production deployment:

- Repository/environment variables: `SUPABASE_URL`,
  `SUPABASE_PUBLISHABLE_KEY`, and `CLOUDFLARE_WORKER_NAME`.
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
