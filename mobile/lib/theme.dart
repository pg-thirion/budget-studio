import 'package:material_ui/material_ui.dart';

enum AppAppearance {
  system,
  light,
  dark,
  amoled;

  static AppAppearance fromPreference(String? value) => values.firstWhere(
    (appearance) => appearance.name == value,
    orElse: () => system,
  );

  String get label => switch (this) {
    system => 'System default',
    light => 'Light',
    dark => 'Dark',
    amoled => 'AMOLED',
  };

  ThemeMode get themeMode => switch (this) {
    system => ThemeMode.system,
    light => ThemeMode.light,
    dark || amoled => ThemeMode.dark,
  };
}

ThemeData ledgerTheme(Brightness brightness, {bool amoled = false}) {
  final dark = brightness == Brightness.dark;
  final black = dark && amoled;
  final background = black
      ? Colors.black
      : dark
      ? const Color(0xff101826)
      : const Color(0xfff4f6f9);
  final panel = black
      ? Colors.black
      : dark
      ? const Color(0xff192638)
      : Colors.white;
  final line = dark ? const Color(0xff304056) : const Color(0xffe0e7ee);
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xff166b64),
    brightness: brightness,
    primary: dark ? const Color(0xff77ddc8) : const Color(0xff166b64),
    surface: panel,
    surfaceDim: black ? Colors.black : null,
    surfaceBright: black ? Colors.black : null,
    surfaceTint: black ? Colors.transparent : null,
    surfaceContainerLowest: background,
    surfaceContainerLow: panel,
    surfaceContainer: panel,
    surfaceContainerHigh: panel,
    surfaceContainerHighest: panel,
    outlineVariant: line,
    onSurface: dark ? const Color(0xffedf2fa) : const Color(0xff17253a),
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: line),
  );
  const buttonSize = Size(48, 48);
  const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      color: panel,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: line),
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: panel,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: panel,
      surfaceTintColor: Colors.transparent,
    ),
    listTileTheme: const ListTileThemeData(
      minTileHeight: 64,
      minVerticalPadding: 12,
      horizontalTitleGap: 16,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: panel,
      border: border,
      enabledBorder: border,
    ),
  );
}
