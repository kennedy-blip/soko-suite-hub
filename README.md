# SokoSuite Hub

Offline-first Flutter portfolio, release index and field deployment notebook for the SokoSuite field-operations ecosystem.

## Run and verify
Generate the native platform folders once (the CI workflow does this automatically):
    flutter create --platforms=android,web --project-name soko_suite_hub .
    flutter pub get
    flutter run
    flutter analyze
    flutter test

## Build
    flutter build web --wasm --release
    flutter build apk --release

Web output: build/web. Android APK: build/app/outputs/flutter-apk/app-release.apk.

## Vercel
Use repository root, build command `flutter build web --wasm --release`, output directory `build/web`. The included scripts/vercel-build.sh installs the Flutter stable SDK when it is not already available, then compiles the Wasm web build. This first SDK download increases build time; for repeatable faster deployments, use a Vercel build image with Flutter preinstalled.

## APK download
Publish the signed binary at `public/downloads/soko-suite-hub.apk`. Settings opens this asset. Never commit signing keys.

## Data and roles
Catalog edits, favorites, settings and notes persist locally. Standard users browse, pin, launch links and submit notes. Admin mode unlocks catalog/release editing and note resolution. Role switching is a local demonstration control, not an authentication boundary; use server-side identity before exposing privileged operations to multiple users.

## Offline behavior
Previously loaded catalog, favorites, settings and notes remain available offline. Remote websites and APK downloads require connectivity. Browser storage may be cleared by the browser or operating system.

## Home Beacon integration

The Home Beacon tab is connected to this house's public HTTPS RPC contract. It fetches active announcements and house configuration, displays maintenance notices, and shows a feedback form only when the house has enabled feedback. Use Refresh to fetch the latest state.

The client configuration is in `lib/services/home_beacon_service.dart`. It contains only the house project ID, Supabase URL and publishable key. Never place a Supabase service-role key in a client app. Feedback submissions include the sender name and follow the server's public rate limit.

After changing the integration or house credentials, rebuild the web app and Android APK:
    flutter pub get
    flutter build web --wasm --release
    flutter build apk --release
