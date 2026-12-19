# Flutter app setup

1. Install Flutter and Android Studio (or use an Android emulator).
2. Run `flutter pub get`.
3. In `lib/api.dart`, keep `10.0.2.2` for Android emulator. For a physical phone, use your computer's LAN IP.
4. Start the backend first.
5. Run `flutter run`.

If testing local HTTP on Android, configure cleartext traffic for debug only. Use HTTPS in production.
