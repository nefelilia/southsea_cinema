# Southsea Cinema

A Flutter application for browsing Southsea Cinema films, choosing tickets and
reviewing past bookings.

## Features

- Browse the film catalogue loaded from a JSON file
- View each film's poster, synopsis, age rating, runtime and screening time
- Choose between zero and five tickets for a film
- Add tickets to a basket
- Remove individual tickets or all tickets for a film
- View ticket and price totals
- Check out and save bookings locally using SQLite
- View past bookings, including their individual ticket items
- Save customer settings with SharedPreferences
- Switch between light and dark themes
- Navigate using the app drawer

## Screenshots

### Home page

![Southsea Cinema home page showing the film catalogue](images/home_page.png)

### Basket

![Southsea Cinema basket page showing selected tickets](images/basket_page.png)

## Installation

1. Install the Flutter SDK and Android Studio.
2. Configure an Android SDK and add Flutter to your system path.
3. Open the project directory.
4. Install the dependencies:

   ```bash
   flutter pub get
   ```

## Running on Android

This app is currently intended for Android.

Start an Android emulator from Android Studio, or connect a physical Android
device with USB debugging enabled.

Check that the device is available:

```bash
flutter devices
```

Run the app:

```bash
flutter run -d <device-id>
```

For example, to open an Android emulator and run the app:

```bash
flutter emulators
flutter emulators --launch <emulator-id>
flutter run
```

The app can also be launched from VS Code using **Run and Debug**.

## Automated tests

Automated unit and widget tests do not require an emulator.

Run all automated tests with:

```bash
flutter test
```

Run a specific test file with:

```bash
flutter test test/main_test.dart
```

## Test coverage

- Starting coverage: 94% with 75 passing tests.
- Final measured coverage: 97.6% with 83 passing tests.
- Verification: temporarily changing the ticket price calculation from
  multiplication to addition caused six tests to fail. Restoring the correct
  calculation made all tests pass again.

Generate the coverage report with:

```bash
flutter test --coverage
```
