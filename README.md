# Notice 101

A small bilingual Flutter notice board for reading campus-style announcements. It demonstrates loading, filtering, optimistic read updates, recoverable save failures, and locally persisted read state using fictional sample notices.

## Features

- Twelve English and Bangla sample notices.
- All and Unread filters with an overall unread count.
- Expandable notice cards and Mark all read.
- Optimistic individual and bulk updates with rollback and snackbar retry.
- SharedPreferences persistence of read IDs across app restarts.
- English/Bangla language switching and light/dark themes.
- Collapsed, one-shot debug controls for load/save failure, a five-second load delay, and an empty response.

## Technology

Flutter and Dart, Riverpod 2 with generated providers, Freezed and JSON serialization, Easy Localization, SharedPreferences, and Flutter's Material 3 widgets.

## Setup and run

1. Install Flutter with Dart 3.8.1 or later.
2. From the project directory, run `flutter pub get`.
3. Run `dart run build_runner build --delete-conflicting-outputs` if generated files need refreshing.
4. Start a device or emulator and run `flutter run`.

## Architecture

```text
lib/
  app.dart                         App shell, locale and theme controls
  main.dart                        Localization and Riverpod bootstrap
  core/
    localization/                  Supported locales and language switcher
    providers/                     Data composition providers
    theme/                          Shared color, spacing and theme tokens
  features/notices/
    domain/                         Notice entity, repository contract, debug contract
    data/                           JSON asset, mock API, model and repository
    presentation/
      providers/                    Notice list state and controller
      screens/                      Notice board screen and UI states
      widgets/                      Notice card and debug panel
assets/
  data/notices.json                 Fictional source notices
  translations/                     English and Bangla UI strings
test/                               Unit and widget tests
```

The presentation controller depends on the domain repository interface. The debug panel depends on a small domain debug-controls contract, which the mock API implements. JSON asset loading and local persistence remain in the data layer.

## Decisions and scope

Read IDs are stored locally and overlaid on the bundled mock data at load time. This preserves the source dataset while keeping a notice read after restart. Debug switches are deterministic and one-shot; they are intended for assessment demonstrations. The UI includes only the required All/Unread filters and does not call a real institutional service.

Category filtering, swipe actions, attachment chips, a production backend, and persistence of language/theme preference are intentionally omitted. Debug controls are included in this assessment build and can be hidden or removed for a production release.

## Tests and checks

Run `dart format .`, `flutter analyze`, and `flutter test` from the project root. Tests cover the mock API, repository persistence, controller state and rollback, localization configuration, and notice board widgets.

## Possible improvements

With more time, add an actual backend, integration tests that automate app restart on a device, theme preference persistence, accessibility audits with assistive technology, and a CI workflow that runs formatting, analysis, and tests.
