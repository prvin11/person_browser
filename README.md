# Person Browser

A Flutter application that lets users browse, search, and view person profiles.

## Tech Stack and Libraries

- Flutter 3 / Dart 3
- `flutter_bloc` for state management and UI state handling
- `dio` for HTTP/network calls
- `get_it` for dependency injection and service location
- `shared_preferences` for local caching of person data
- `flutter_test` for unit testing
- `flutter_lints` to keep code quality consistent

> Note: Person data was generated using [Mockaroo](https://mockaroo.com/) and hosted as JSON via GitHub-hosted API; the app fetches this data over REST using `dio`. Hosted API link [Github-hosted API](https://prvin11.github.io/host_api/mock_persons_data.json)

## Architecture and Design

This project uses a clean layered structure:

- `presentation` layer: UI widgets, pages, and `PersonDataBloc`
- `domain` layer: repository interface, failure handling, and API service abstraction
- `data` layer: datasource implementations, caching, and model parsing

Key design decisions:

- `Bloc` pattern separates UI from business logic and asynchronous data flow.
- `GetIt` centralizes dependency injection in `injection_container.dart`.
- `PersonRepository` handles remote fetch and local cache fallback.
- Cache fallback with `SharedPreferences` improves resilience when network calls fail.
- Search is implemented by filtering loaded person data in the presentation layer.

## What Was Focused On

- Building a feature-based folder structure under `lib/features/home`
- Implementing state management with `PersonDataBloc`
- Supporting offline fallback through local caching
- Providing list navigation and person detail views
- Writing repository tests to validate remote and cache behavior

## Improvements With More Time

- Replace mock data services with a real remote API endpoint
- Add more UI polish, responsive layout, and animations
- Increase test coverage with widget and bloc tests
- Add pagination or lazy loading for large datasets
- Extract shared theme and widget components
- Add better error reporting and environment configuration

## Configure the Flutter SDK in VS Code

If you are using VS Code, follow these steps to set up the Flutter environment:

1. Install the Flutter SDK from [archive](https://docs.flutter.dev/install/archive) and add it to your PATH.
2. Ensure the Flutter SDK path is added to your environment variables. If it is not, add it manually.
3. Install the Flutter and Dart extensions in VS Code.
4. Open the inner package folder `person_browser/person_browser` in VS Code.
5. Run `flutter pub get` in the terminal or use the command palette: `Flutter: Get Packages`.
6. Select a device from the status bar and run `Flutter: Run`, or use `flutter run`.

## Running the App

The Flutter app package is inside `person_browser/person_browser`.

A built APK file is also included in this project for direct Android installation in apk_build folder.

To run the app from source, open a terminal and run:

```bash
cd person_browser/person_browser
flutter pub get
flutter run
```

On Android, launch an emulator or connect a physucal device with USB debugging enabled before running the app.

If you open the inner package directly in VS Code, use:

```bash
flutter pub get
flutter run
```

## Running Tests

From the inner app folder run:

```bash
cd person_browser/person_browser
flutter test
```

This executes unit tests including repository caching and error handling tests.
