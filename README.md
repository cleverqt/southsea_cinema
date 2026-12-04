# Southsea Cinema

Southsea Cinema is an Android Flutter coursework app for browsing films, selecting tickets, adding them to a basket and reviewing saved booking history. The app stores bookings locally with SQLite and allows the theme to be switched between light and dark modes.

## Features

- Browse movies loaded from the bundled `assets/data/movies.json` file.
- View movie posters, descriptions, age ratings, screening times and ticket prices.
- Choose one to three tickets for a selected film.
- Add tickets to an in-memory basket and review the basket total.
- Remove tickets from the basket.
- Complete checkout and save a booking locally in SQLite.
- View saved booking history, including booking number, summary, total and date.
- Navigate with the existing application drawer.
- Switch between light and dark themes from Settings.
- Persist the selected theme with `SharedPreferencesAsync`; dark mode is the default.
- Enter Settings details and validate the email address before saving.

## Platform

The app runs on Android only. Booking history uses a SQLite database file on the device. The app is not currently supported in a browser or on desktop platforms.

## Getting Started

### Prerequisites

- Flutter with the Android toolchain configured.
- Android Studio or Android SDK command-line tools.
- An Android emulator or Android device.
- Git.

### Android Setup

1. Install Android Studio and a supported Android SDK.
2. Create a virtual device using Android Virtual Device Manager, or enable USB debugging on a physical Android device.
3. Start the emulator or connect the device.
4. Confirm that Flutter detects it:

```bash
flutter devices
```

### Clone

```bash
git clone https://github.com/YOUR-USERNAME/southsea_cinema.git
cd southsea_cinema
```

Replace `YOUR-USERNAME` with your GitHub username.

### Install Dependencies

```bash
flutter pub get
```

### Run

Start an Android emulator or connect an Android device, then run:

```bash
flutter run
```

You can also run the app with Visual Studio Code using one of the Android launch targets shown in the Run and Debug panel.

## Theme Setting

The Settings page provides a **Dark Mode** switch. Switching to light mode changes the app theme and stores the selection with `SharedPreferencesAsync`. Switching back to dark mode restores and stores dark mode.

If no valid theme preference is stored, the app uses dark mode as the default. The saved selection is loaded when the app starts.

## Tests

Run the automated unit and widget tests with:

```bash
flutter test
```

These tests cover project models, repositories, SQLite database operations, views and widgets. Database tests use an isolated SQLite implementation where required. The theme preference tests use in-memory preferences.

To run a specific test file:

```bash
flutter test test/repositories/theme_preferences_test.dart
```

To measure test coverage:

```bash
flutter test --coverage
```

The coverage report is written to `coverage/lcov.info`.

## Project Structure

- `lib/models/` contains the movie, basket item and booking data classes.
- `lib/repositories/` contains the movie, basket and theme preference repositories.
- `lib/database/` contains the SQLite database used for booking history.
- `lib/views/` contains the home, movie listing, basket and settings screens.
- `lib/widgets/` contains the navigation drawer, movie card and reusable primary button.
- `assets/data/` contains the bundled movie data.
- `test/` contains unit and widget tests corresponding to the project components.

## Important Limitations

- The app is designed for Android only.
- Web and desktop builds are not supported.
- The basket is held in memory and is cleared after checkout or when the app state is disposed.
- SQLite is used to persist booking history on the device.
- The theme preference is persisted with `SharedPreferencesAsync`.
- Settings form fields are not currently persisted after navigation or app restart.
- The app does not use cloud accounts or synchronisation.
