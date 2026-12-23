import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speed_funner/screens/timer_cubit.dart';
import 'package:speed_funner/screens/timer_orchestration.dart';
import 'package:speed_funner/theme/theme_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  // Ensure Flutter is initialized before we load preferences.
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final themeModeString = prefs.getString('themeMode') ?? 'dark';
  final initialThemeMode = themeModeString == 'dark'
      ? ThemeMode.dark
      : ThemeMode.light;

  // Debug builds only: release builds must not log.
  if (kDebugMode) {
    final time = DateTime.now().toIso8601String().substring(11, 19);
    debugPrint('Speed Funner started at $time with the $themeModeString theme');
  }

  runApp(MyApp(initialThemeMode: initialThemeMode));
}

class MyApp extends StatefulWidget {
  final ThemeMode initialThemeMode;
  const MyApp({super.key, required this.initialThemeMode});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  void _setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'themeMode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );

    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Note: A full app restart (not just a hot reload) is needed to see the
    // initial theme change after the first time.
    return BlocProvider(
      create: (_) => TimerCubit(),
      child: MaterialApp(
        title: 'Speed Funner',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        home: TimerOrchestration(onThemeModeChanged: _setThemeMode),
      ),
    );
  }
}
