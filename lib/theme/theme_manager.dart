import 'package:flutter/material.dart';
import 'package:speed_funner/screens/timer_style.dart';
import 'package:speed_funner/theme/timer_theme.dart';

class AppTheme {
  // Light Theme Timer Colors
  static const _lightTimerNormal = TimerTheme(
    borderColor: Colors.grey,
    backgroundColor: Colors.transparent,
    numberColor: Colors.black,
    labelColor: Colors.black54,
  );

  static const _lightTimerCaution = TimerTheme(
    borderColor: Colors.orange,
    backgroundColor: Color(0x15FF9800), // Light orange fill
    numberColor: Colors.black,
    labelColor: Colors.black,
  );

  static const _lightTimerWarning = TimerTheme(
    borderColor: Colors.red,
    backgroundColor: Color(0x15F44336), // Light red fill
    numberColor: Colors.black,
    labelColor: Colors.black,
  );

  // Dark Theme Timer Colors
  static const _darkTimerNormal = TimerTheme(
    borderColor: Colors.grey,
    backgroundColor: Colors.transparent,
    numberColor: Colors.white,
    labelColor: Colors.white70,
  );

  static const _darkTimerCaution = TimerTheme(
    borderColor: Colors.yellow,
    backgroundColor: Color(0x15FFEB3B), // Light yellow fill
    numberColor: Colors.yellow,
    labelColor: Colors.white,
  );

  static const _darkTimerWarning = TimerTheme(
    borderColor: Colors.redAccent,
    backgroundColor: Color(0x15FF5252), // Light red fill
    numberColor: Colors.redAccent,
    labelColor: Colors.white,
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.light,
      ).inversePrimary,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      _lightTimerNormal,
      _lightTimerCaution,
      _lightTimerWarning,
      TimerTheme(
        normal: TimerStyle(
          borderColor: Colors.grey,
          numberColor: Colors.black,
          labelColor: Colors.black54,
        ),
        caution: TimerStyle(
          borderColor: Colors.orange,
          numberColor: Colors.black,
          labelColor: Colors.black,
        ),
        warning: TimerStyle(
          borderColor: Colors.red,
          numberColor: Colors.black,
          labelColor: Colors.black,
        ),
      ),
    ],
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.dark,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      ).inversePrimary,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      _darkTimerNormal,
      _darkTimerCaution,
      _darkTimerWarning,
      TimerTheme(
        normal: TimerStyle(
          borderColor: Colors.grey,
          numberColor: Colors.white,
          labelColor: Colors.white70,
        ),
        caution: TimerStyle(
          borderColor: Colors.yellow,
          numberColor: Colors.yellow,
          labelColor: Colors.white,
        ),
        warning: TimerStyle(
          borderColor: Colors.redAccent,
          numberColor: Colors.redAccent,
          labelColor: Colors.white,
        ),
      ),
    ],
  );
}
