import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'nez_colors.dart';
import 'app_theme.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  static const _key = 'theme_mode';

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value == 'light') {
      state = ThemeMode.light;
    } else if (value == 'dark') {
      state = ThemeMode.dark;
    } else {
      state = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    if (mode == ThemeMode.system) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, mode.name);
    }
  }
}

// Create the Light Theme with NezColors.light
final ThemeData nezLightTheme = appTheme.copyWith(
  scaffoldBackgroundColor: NezColors.light.canvas,
  cardColor: NezColors.light.card,
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    primary: NezColors.light.coral,
    onPrimary: Colors.white,
    surface: NezColors.light.card,
    onSurface: NezColors.light.ink,
    error: NezColors.light.error,
    onError: Colors.white,
  ),
  cardTheme: CardThemeData(
    color: NezColors.light.card,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(24)),
    ),
    margin: EdgeInsets.zero,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: NezColors.light.card,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(28)),
    ),
    titleTextStyle: TextStyle(
      color: NezColors.light.ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    contentTextStyle: TextStyle(
      color: NezColors.light.ink,
      fontSize: 14,
    ),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: NezColors.light.card,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: NezColors.light.canvas,
    elevation: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: NezColors.light.ink),
    titleTextStyle: TextStyle(
      color: NezColors.light.ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
  ),
  dividerColor: NezColors.light.strokeLight,
  textTheme: appTheme.textTheme.apply(
    bodyColor: NezColors.light.ink,
    displayColor: NezColors.light.ink,
  ),
  extensions: [NezColors.light],
);

// Create the Dark Theme with NezColors.dark (Warm Charcoal)
final ThemeData nezDarkTheme = appTheme.copyWith(
  scaffoldBackgroundColor: NezColors.dark.canvas,
  cardColor: NezColors.dark.card,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    primary: NezColors.dark.coral,
    onPrimary: Colors.white,
    surface: NezColors.dark.card,
    onSurface: NezColors.dark.ink,
    error: NezColors.dark.error,
    onError: Colors.white,
  ),
  cardTheme: CardThemeData(
    color: NezColors.dark.card,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(24)),
    ),
    margin: EdgeInsets.zero,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: NezColors.dark.card,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(28)),
    ),
    titleTextStyle: TextStyle(
      color: NezColors.dark.ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    contentTextStyle: TextStyle(
      color: NezColors.dark.ink,
      fontSize: 14,
    ),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: NezColors.dark.card,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: NezColors.dark.canvas,
    elevation: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: NezColors.dark.ink),
    titleTextStyle: TextStyle(
      color: NezColors.dark.ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
  ),
  dividerColor: NezColors.dark.strokeLight,
  textTheme: appTheme.textTheme.apply(
    bodyColor: NezColors.dark.ink,
    displayColor: NezColors.dark.ink,
  ),
  extensions: [NezColors.dark],
);
