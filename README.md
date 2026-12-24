# Speed Funner

A speed run timer built with Flutter. Count up from zero, or count down to a finish
line with checkpoints along the way to show whether you're on pace.

Speed Funner is in early development. The core timer works on a single screen, and
some features are not finished yet.

## Features

- **Count up** from zero.
- **Count down** from a time you set in hours, minutes and seconds (5 minutes by
  default).
- **Count down through even checkpoints.** Choose up to 20 checkpoints and the app
  splits the countdown into equal parts. Each checkpoint gets its own timer, all
  running together, and the main timer is the final checkpoint.
- **Start, stop and reset.** Reset also clears the checkpoints.
- **Color warnings.** Countdown timers change color in the last 60 seconds, change
  again in the last 30, and are labeled "EXPIRED" at zero.
- **Light and dark themes.** Your choice is saved between launches; dark is the
  default.

### Not finished yet

- **Ragged checkpoints** (unevenly spaced) can be selected, but currently work the
  same as even checkpoints.
- Timer settings and checkpoints are not saved when the app closes.

## Tests

```sh
flutter test --coverage
```

Unit and widget tests are in `test/`, one file per source file. They cover the
timer logic, the screens and dialogs, and saving the theme. Every file in `lib/`
should stay at 80% line coverage or better.

## Platforms

The project is set up for iOS, Android and macOS.

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44.0 or newer, plus
Xcode for iOS and macOS, or the Android SDK for Android. iOS and macOS use Swift
Package Manager, so CocoaPods is not needed.

```sh
git clone https://github.com/airlemental/speed-funner.git
cd speed-funner
flutter pub get
flutter run
```

Launch configurations for VS Code are in `.vscode/launch.json`.

## Project structure

```
lib/
  main.dart     App entry point and saved theme
  screens/      Timer screen, its state (TimerCubit) and timer style
  theme/        Light and dark themes, timer colors
  widgets/      Main timer, checkpoint timer and confirmation dialog
```

State is managed with [flutter_bloc](https://pub.dev/packages/flutter_bloc).

## License

[GNU General Public License v3.0](LICENSE)
