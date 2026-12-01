# People Manager

Prosta aplikacja na Androida do przechowywania danych osób, przygotowana we Flutterze na ćwiczenia 4 i 5 z Testowania Oprogramowania. Interfejs aplikacji jest po angielsku.

Repozytorium: [anhelinakruk/people-manager-flutter](https://github.com/anhelinakruk/people-manager-flutter).

## Funkcje

- **Add person**: dodawanie osoby przez formularz.
- **People list**: wyświetlanie zapisanych osób i ich danych.
- **Delete person**: usuwanie wybranego rekordu po potwierdzeniu.
- **Edit person**: edycja danych istniejącej osoby.
- Przyciski na ekranie głównym, dolny pasek nawigacji i przycisk powrotu.
- Lokalne przechowywanie danych w SQLite.

Każda osoba ma zapisane: imię, nazwisko, datę urodzenia, numer telefonu, e-mail i adres. Numer rekordu pozwala odróżnić również osoby o identycznych danych.

## Technologie

- Flutter 3.41.8 i Dart 3.11.5.
- SQLite przez bibliotekę `sqflite`.
- Biblioteka `path` do budowania ścieżki pliku bazy.
- Android SDK i JDK 17 do kompilacji APK.

## Uruchomienie

Wymagane są Flutter SDK, Android SDK oraz emulator Androida lub telefon z włączonym debugowaniem USB.

```bash
git clone https://github.com/anhelinakruk/people-manager-flutter.git
cd people-manager-flutter
flutter pub get
flutter run
```

Folder projektu można też otworzyć w Android Studio lub VS Code z obsługą Fluttera.

## Budowanie i instalacja APK

W folderze projektu:

```bash
flutter build apk --debug
adb devices
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

APK znajduje się w `build/app/outputs/flutter-apk/app-debug.apk`. Urządzenie lub emulator musi być uruchomione i widoczne na liście `adb devices`. Udana instalacja kończy się komunikatem `Success`. Aplikacja jest dostępna pod nazwą **People Manager**.

Opcja `-r` aktualizuje istniejącą instalację z zachowaniem jej danych. Pliki kompilacji, w tym APK, są pomijane przez Git i powstają lokalnie.

## Organizacja kodu

- `lib/main.dart`: uruchomienie aplikacji i motyw.
- `lib/screens/home_screen.dart`: ekran główny i nawigacja.
- `lib/screens/person_form_screen.dart`: wspólny formularz dodawania i edycji.
- `lib/screens/people_list_screen.dart`: lista danych i wybór osoby do edycji.
- `lib/screens/delete_person_screen.dart`: potwierdzanie i usuwanie osoby.
- `lib/widgets/person_card.dart`: karta danych osoby.
- `lib/models/person.dart`: model danych osoby.
- `lib/data/person_database.dart`: tworzenie bazy, dodawanie, odczyt, aktualizacja i usuwanie rekordów.

## Założenia

- Wszystkie sześć pól formularza jest wymaganych; same spacje nie wystarczają.
- Data urodzenia jest wybierana z kalendarza od 1900-01-01 do dzisiaj i zapisywana jako `YYYY-MM-DD`.
- Telefon zawiera 7-15 cyfr. Dopuszczalne są początkowy `+`, spacje, nawiasy i myślniki.
- E-mail jest sprawdzany pod kątem podstawowego formatu `nazwa@domena.tld`.
- Imię, nazwisko i adres mogą zawierać polskie znaki. Adres może być wielowierszowy.
- Spacje z początku i końca pól tekstowych są usuwane przed zapisem.
- Takie same dane można zapisać jako odrębne rekordy; operacje edycji i usuwania wskazują rekord przez jego `id`.
- Lista pokazuje najnowsze rekordy jako pierwsze i pobiera dane ponownie przy otwarciu lub odświeżeniu.
- Powrót z formularza bez zapisu porzuca wprowadzone zmiany.
- Usunięcie wymaga potwierdzenia. Anulowanie pozostawia rekord w bazie.

## Stan projektu

Zaimplementowano dodawanie, listę, usuwanie i dodatkową edycję osób. Analiza kodu i kompilacja APK zakończyły się powodzeniem. Instalację APK przez `adb` potwierdzono komunikatem `Success`.

Projekt nie zawiera obecnie testów automatycznych. Pełne sprawdzenie scenariuszy użytkownika, trwałości danych po ponownym uruchomieniu aplikacji i przypadków brzegowych jest osobnym etapem. Sprawozdanie ze zrzutami ekranów pozostaje do przygotowania.
