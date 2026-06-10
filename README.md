# Task Manager — Flutter App

## Requirements
- Flutter SDK (stable) → [flutter.dev](https://flutter.dev/docs/get-started/install)
- For Android: Android Studio + USB debugging enabled on device
- For iOS: Xcode + Apple Developer account

## Run on Android

bash
flutter pub get
flutter run

Plug in your Android device → enable **USB Debugging** (Settings → Developer Options) → done.

## Run on iOS

bash
flutter pub get
open ios/Runner.xcworkspace   # opens Xcode

In Xcode → select your device → set your Apple ID under **Signing & Capabilities** → hit ▶ Run.

Or from terminal:
bash
flutter run

## Build Release APK (Android)
bash
flutter build apk --release
Output: `build/app/outputs/flutter-apk/app-release.apk`

## Build Release IPA (iOS)

bash
flutter build ipa --release

