import 'package:material_ui/material_ui.dart';

/// Corner radius for cards, artwork, sheets, and dialogs. Buttons, chips, and
/// search fields are always full pills.
const surfaceRadius = 16.0;

const _darkColors = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFFFFFFF),
  onPrimary: Color(0xFF000000),
  primaryContainer: Color(0xFFFFFFFF),
  onPrimaryContainer: Color(0xFF000000),
  secondary: Color(0xFFF5F5F7),
  onSecondary: Color(0xFF000000),
  secondaryContainer: Color(0xFF202024),
  onSecondaryContainer: Color(0xFFF5F5F7),
  error: Color(0xFFFF6B6B),
  onError: Color(0xFF000000),
  surface: Color(0xFF000000),
  onSurface: Color(0xFFF5F5F7),
  onSurfaceVariant: Color(0xFFA1A1AA),
  surfaceDim: Color(0xFF000000),
  surfaceBright: Color(0xFF2A2A2F),
  surfaceContainerLowest: Color(0xFF0A0A0C),
  surfaceContainerLow: Color(0xFF141416),
  surfaceContainer: Color(0xFF141416),
  surfaceContainerHigh: Color(0xFF202024),
  surfaceContainerHighest: Color(0xFF2A2A2F),
  outline: Color(0xFFA1A1AA),
  outlineVariant: Color(0xFF2A2A2F),
  inverseSurface: Color(0xFFF5F5F7),
  onInverseSurface: Color(0xFF000000),
  inversePrimary: Color(0xFF000000),
  surfaceTint: Colors.transparent,
);

const _lightColors = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF000000),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFF000000),
  onPrimaryContainer: Color(0xFFFFFFFF),
  secondary: Color(0xFF141416),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFE9E9EC),
  onSecondaryContainer: Color(0xFF141416),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  onSurface: Color(0xFF141416),
  onSurfaceVariant: Color(0xFF636366),
  surfaceDim: Color(0xFFE9E9EC),
  surfaceBright: Color(0xFFFFFFFF),
  surfaceContainerLowest: Color(0xFFFAFAFB),
  surfaceContainerLow: Color(0xFFF4F4F6),
  surfaceContainer: Color(0xFFF4F4F6),
  surfaceContainerHigh: Color(0xFFE9E9EC),
  surfaceContainerHighest: Color(0xFFDCDCE0),
  outline: Color(0xFF76767B),
  outlineVariant: Color(0xFFDCDCE0),
  inverseSurface: Color(0xFF141416),
  onInverseSurface: Color(0xFFF5F5F7),
  inversePrimary: Color(0xFFFFFFFF),
  surfaceTint: Colors.transparent,
);

extension AppColors on ColorScheme {
  /// Red for favorites, darker on light surfaces to keep it legible.
  Color get favorite => brightness == Brightness.dark
      ? Colors.redAccent
      : const Color(0xFFE11D48);

  /// Subtle outlines separate grouped controls from the page in both themes.
  BorderSide get surfaceBorder => BorderSide(color: outlineVariant);
}

ColorScheme _colorsFor(Brightness brightness) =>
    brightness == Brightness.dark ? _darkColors : _lightColors;

/// The color of a cover without an image, genre color, or chosen design. It
/// differs from the cards that hold covers.
Color defaultCoverColor(Brightness brightness) =>
    _colorsFor(brightness).surfaceContainerHighest;

ThemeData appTheme(Brightness brightness) {
  final colors = _colorsFor(brightness);
  final card = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(surfaceRadius),
  );
  Color selectedOr(Set<WidgetState> states, Color selected, Color other) =>
      states.contains(WidgetState.selected) ? selected : other;
  final base = ThemeData(useMaterial3: true, colorScheme: colors);
  // Component styles extend these to keep each platform's font family.
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(
        color: colors.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -.4,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurface,
        side: colors.surfaceBorder,
        shape: const StadiumBorder(),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: colors.onSurface),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      color: WidgetStateProperty.resolveWith(
        (states) =>
            selectedOr(states, colors.primary, colors.surfaceContainerHigh),
      ),
      labelStyle: text.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (states) => selectedOr(states, colors.onPrimary, colors.onSurface),
        ),
      ),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(surfaceRadius),
        borderSide: BorderSide.none,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: card.copyWith(side: colors.surfaceBorder),
    ),
    dialogTheme: DialogThemeData(shape: card),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(surfaceRadius),
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      inactiveTrackColor: colors.surfaceContainerHighest,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
      disabledActiveTickMarkColor: Colors.transparent,
      disabledInactiveTickMarkColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: selectedOr(states, colors.primary, colors.onSurfaceVariant),
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: selectedOr(states, colors.primary, colors.onSurfaceVariant),
        ),
      ),
    ),
  );
}
