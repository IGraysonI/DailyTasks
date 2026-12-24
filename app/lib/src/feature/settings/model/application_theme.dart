import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// {@template app_theme}
/// An immutable class that holds properties needed to build a [ThemeData] for the app.
/// {@endtemplate}
@immutable
final class ApplicationTheme with Diagnosticable {
  /// {@macro app_theme}
  const ApplicationTheme({required this.themeMode});

  /// The type of theme to use.
  final ThemeMode themeMode;

  /// The default theme to use.
  static const defaultTheme = ApplicationTheme(themeMode: ThemeMode.system);

  /// Arknights-styled light color scheme.
  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0098DC),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFB8E4F7),
    onPrimaryContainer: Color(0xFF00344B),
    secondary: Color(0xFF2E2E2E),
    onSecondary: Color(0xFFF4F4F4),
    secondaryContainer: Color(0xFFD0D0D0),
    onSecondaryContainer: Color(0xFF262626),
    tertiary: Color(0xFFFFD802),
    onTertiary: Color(0xFF1A1A1A),
    error: Color(0xFFE0393E),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFE8E8E8),
    onSurface: Color(0xFF262626),
    onSurfaceVariant: Color(0xFF7D7D7D),
    surfaceContainerLowest: Color(0xFFF2F2F2),
    surfaceContainerLow: Color(0xFFDEDEDE),
    surfaceContainer: Color(0xFFD9D9D9),
    surfaceContainerHigh: Color(0xFFCFCFCF),
    surfaceContainerHighest: Color(0xFFBDBDBD),
    outline: Color(0xFF7D7D7D),
    outlineVariant: Color(0xFFC9C9C9),
    inverseSurface: Color(0xFF2E2E2E),
    onInverseSurface: Color(0xFFF4F4F4),
    surfaceTint: Color(0x00000000),
  );

  /// Arknights-styled dark color scheme.
  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF23ADE5),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF004C6E),
    onPrimaryContainer: Color(0xFFCDEFFF),
    secondary: Color(0xFF3B3B3B),
    onSecondary: Color(0xFFF4F4F4),
    secondaryContainer: Color(0xFF333333),
    onSecondaryContainer: Color(0xFFE6E6E6),
    tertiary: Color(0xFFFFD802),
    onTertiary: Color(0xFF1A1A1A),
    error: Color(0xFFFF5A5F),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFF151515),
    onSurface: Color(0xFFE6E6E6),
    onSurfaceVariant: Color(0xFF8E8E8E),
    surfaceContainerLowest: Color(0xFF0F0F0F),
    surfaceContainerLow: Color(0xFF262626),
    surfaceContainer: Color(0xFF1F1F1F),
    surfaceContainerHigh: Color(0xFF2C2C2C),
    surfaceContainerHighest: Color(0xFF4A4A4A),
    outline: Color(0xFF8E8E8E),
    outlineVariant: Color(0xFF363636),
    inverseSurface: Color(0xFFE6E6E6),
    onInverseSurface: Color(0xFF262626),
    surfaceTint: Color(0x00000000),
  );

  /// Builds the Arknights-styled [ThemeData] for the given [brightness].
  ThemeData buildThemeData(Brightness brightness) {
    final colors = brightness == Brightness.dark ? darkColorScheme : lightColorScheme;
    const sharpShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(2)));
    final cutButtonStyle = ButtonStyle(shape: WidgetStateProperty.all(arkCutShape));
    final base = ThemeData.from(colorScheme: colors, useMaterial3: true);
    return base.copyWith(
      textTheme: _withArkFont(base.textTheme),
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.secondary,
        foregroundColor: colors.onSecondary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: arkFontFamily,
          color: colors.onSecondary,
          fontSize: 20,
          fontWeight: FontWeight.w500,
          letterSpacing: 1,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        shape: sharpShape.copyWith(side: BorderSide(color: colors.outlineVariant)),
      ),
      dialogTheme: DialogThemeData(backgroundColor: colors.surfaceContainer, shape: sharpShape),
      popupMenuTheme: PopupMenuThemeData(color: colors.surfaceContainer, shape: sharpShape),
      elevatedButtonTheme: ElevatedButtonThemeData(style: cutButtonStyle),
      filledButtonTheme: FilledButtonThemeData(style: cutButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: cutButtonStyle),
      textButtonTheme: TextButtonThemeData(style: cutButtonStyle),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        // Field names stay visible while a value is entered.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelStyle: TextStyle(fontFamily: arkFontFamily, color: colors.onSurfaceVariant, letterSpacing: 1),
        fillColor: colors.surfaceContainerLow,
        border: UnderlineInputBorder(borderSide: BorderSide(color: colors.outline)),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.outline)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.primary, width: 2)),
        errorBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.error)),
      ),
      listTileTheme: ListTileThemeData(iconColor: colors.onSurfaceVariant),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1),
      chipTheme: ChipThemeData(
        shape: sharpShape.copyWith(side: BorderSide(color: colors.outlineVariant)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: colors.secondary, borderRadius: BorderRadius.circular(2)),
        textStyle: TextStyle(color: colors.onSecondary, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.inverseSurface,
        contentTextStyle: TextStyle(color: colors.onInverseSurface),
        actionTextColor: colors.primary,
        shape: sharpShape,
      ),
    );
  }

  /// Headings and labels use the Ark font, body text the system font.
  static TextTheme _withArkFont(TextTheme text) {
    TextStyle? ark(TextStyle? style) => style?.copyWith(fontFamily: arkFontFamily);
    return text.copyWith(
      displayLarge: ark(text.displayLarge),
      displayMedium: ark(text.displayMedium),
      displaySmall: ark(text.displaySmall),
      headlineLarge: ark(text.headlineLarge),
      headlineMedium: ark(text.headlineMedium),
      headlineSmall: ark(text.headlineSmall),
      titleLarge: ark(text.titleLarge),
      titleMedium: ark(text.titleMedium),
      titleSmall: ark(text.titleSmall),
      labelLarge: ark(text.labelLarge),
      labelMedium: ark(text.labelMedium),
      labelSmall: ark(text.labelSmall),
    );
  }

  /// Copy with method to create a new instance of [ApplicationTheme]
  /// with the same properties as this instance, but with the specified
  /// properties replaced with the new values.
  ApplicationTheme copyWith({ThemeMode? themeMode}) => ApplicationTheme(themeMode: themeMode ?? this.themeMode);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<ThemeMode>('type', themeMode));
  }

  @override
  bool operator ==(Object other) => identical(this, other) || other is ApplicationTheme && themeMode == other.themeMode;

  @override
  int get hashCode => themeMode.hashCode;
}
