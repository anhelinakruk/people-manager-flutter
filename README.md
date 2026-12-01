# People Manager

Aplikacja na Androida do dodawania, wyświetlania, edycji i usuwania danych osób. Projekt na ćwiczenia 4 i 5 z Testowania Oprogramowania.

**Technologie:** Flutter, Dart, SQLite (`sqflite`).

## Uruchomienie

Wymagane: Flutter SDK, Android SDK, JDK 17 oraz emulator lub telefon z debugowaniem USB.

```bash
flutter pub get
flutter run
```

## Budowanie i instalacja APK

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```
