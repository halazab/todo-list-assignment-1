import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _seed = Color(0xFF3F51B5);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
  );

  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
  );
}

/// Spacing tokens on the 8 dp grid.
abstract final class AppSpacing {
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
}
