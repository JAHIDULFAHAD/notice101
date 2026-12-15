# Notice 101

A small notice board for students, built with Flutter. One screen: notices list,
unread ones stand out, tap a notice to open it in place and it gets marked as read.

## How to run

Needs Flutter stable (tested with 3.50.3, Dart 3.14).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # only if you change models/providers
flutter run
```

Check:

```bash
flutter analyze
```

The generated files (`*.g.dart`, `*.freezed.dart`) are committed so the app runs
without running build_runner first.

### Trying the different states

The first load always takes **5 seconds** so the skeleton is visible.

| State | How to see it |
| --- | --- |
| Loading | Open the app (5 s skeleton) |
| Empty | Uncomment `// list = [];` in `mock_notice_adapter.dart` (comments out the real response) |
| Error | Turn off wifi and open the app / press Retry. Or `⋮` → *Debug: reload and fail once* |
| Save failed (rollback) | `⋮` → *Debug: fail next save*, then tap an unread notice |
| All caught up | Unread chip → *Mark all read* |

The `⋮` debug menu only shows in debug builds.

Language (English / Bangla) and light / dark follow the phone's settings.

## Project structure

```
lib/
  main.dart                 wires the data layer into the domain provider
  app.dart                  MaterialApp.router, theme, locale
  core/
    debug/                  debug switches (fail next load/save, empty)
    router/                 go_router (one route)
    storage/                SharedPreferences provider
    theme/                  palette, spacing, ThemeExtensions
  features/notices/
    domain/                 Notice, NoticeFeed (freezed), NoticeRepository, NoticeFailure
    data/                   DTOs, NoticeApi (dio), mock adapter, local store, repository impl
    presentation/           controller, filter, time label, screen, widgets
assets/
  mock/notices.json         12 notices, English + Bangla
  translations/en.json, bn.json
```

## Key decisions

- **Mock API as a Dio `HttpClientAdapter`.** The app talks to Dio like a real
  server (`GET /notices`, `POST /notices/{id}/read`, `POST /notices/read-all`).
  Swapping to a real backend means removing one line in `notice_dio.dart`.
  The adapter keeps read flags in memory, so the next GET returns the new state.
- **Offline is real.** The adapter does a quick DNS lookup before answering, so
  turning off wifi really shows the error state, and Retry works after reconnecting.
- **Screens never import the data layer.** `noticeRepositoryProvider` lives in
  `domain/` and throws by default. `main.dart` overrides it with the real
  implementation. The controller and widgets only know the domain.
- **Optimistic updates with targeted rollback.** The list changes first, then the
  save runs. On failure only the ids that were changed are flipped back (not the
  whole old list), so a refresh that happened in between is not lost.
- **Double taps.** The controller keeps a set of ids that are being saved, and a
  flag for mark all read. A second tap while saving is ignored.
- **Read state after restart.** After a successful save the flag is stored in
  SharedPreferences. On load, saved flags win over what the mock server says
  (the mock server forgets everything when the app is killed).
- **Unread filter is done on the client.** Switching chips doesn't wait 5 seconds
  again. The notice you just opened stays visible in the Unread tab until you
  close it or change the chip, otherwise it would vanish the moment you tap it.
- **Unread without colour alone.** Unread cards have a bold title, a dot + the word
  "New", a stronger border, and a screen reader label. Read cards fade to 55%.
- **Time labels use `server_time`** from the response, not the phone clock, so
  "2 h ago" is stable with mock data.
- **Riverpod 3 auto retry is turned off** (`retry: (_, _) => null`) so the error
  view and the manual Retry button behave as the brief asks.
- **`material_ui` instead of `package:flutter/material.dart`.** Flutter 3.50
  deprecates the built-in material library. The app imports `material_ui`, and
  its `GlobalMaterialLocalizations.delegates` are listed before
  easy_localization's delegates in `app.dart`.
- **No magic numbers in widgets.** Colours come from `AppColors`, spacing from
  `AppSpacing`, and fixed sizes (icon box, dot, skeleton) from `AppSizes`. All
  three are `ThemeExtension`s.
- **Saves take 0.8 s, loads 5 s.** The brief asks for a 5 s load. Making every
  save wait 5 s felt too slow, and 0.8 s is still enough to see the rollback.

## Bonus done

- Category filter chips (Exams / Classes, as in the wireframe)
- Swipe left or right to mark read / unread, with Undo. Marking unread needs
  one call that is not in the brief's table, `POST /notices/{id}/unread`, so the
  mock has it.
- Attachment chip when a notice has a link

## What I cut

- Only what the brief asks for. No in-app language or theme switch (both follow
  the phone), no extra chips, no tests.
- The attachment chip only shows that there is a link. It doesn't open it.
- The brief's sample uses `published_at: "09:45:00"`. I used full ISO dates so
  "Yesterday" / "Mon" can be worked out.

## With more time

- Unit and widget tests for the controller, rollback and empty states
- Queue failed saves and retry them when the connection comes back
- Pagination and real push for new notices
- Open attachments with `url_launcher`

## Screen recording

[`screenshots/demo.mp4`](screenshots/demo.mp4) (about 30 s): loading, open a
notice, swipe with Undo, save failed with rollback, mark all read.

## Screenshots

See [`screenshots/`](screenshots): loading, list, opened notice, save failed
(rollback), all caught up, Bangla, dark mode, error and empty.

## iOS note

With Xcode 27 the iOS target needs 15.0 and the x86_64 simulator
slice is excluded (already set in `Podfile` and the Xcode project). If the build
fails with *"resource fork, Finder information, or similar detritus not allowed"*,
the project is probably inside an iCloud-synced folder; move it out or run
`xattr -cr .` and `flutter clean`.

## AI usage

See [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).
