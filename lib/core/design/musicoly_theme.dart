import 'package:flutter/material.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';

/// Signature matching `choicenew/material_ui`'s `MaterialSurfaceBuilder`.
///
/// Mirrors the external surface decorator contract so Musicoly can plug
/// directly into `package:material_ui/material_ui.dart`'s
/// `MaterialSurfaceDecorator` once all micro-packages migrate off deprecated
/// `package:flutter/material.dart` (Flutter 3.47+).
typedef TactileSurfaceBuilder =
    Widget Function(BuildContext context, Widget child, ShapeBorder? shape);

/// A [ThemeExtension] mirroring `MaterialSurfaceDecorator` from the sibling
/// `choicenew/material_ui` fork.
@immutable
class TactileSurfaceDecorator extends ThemeExtension<TactileSurfaceDecorator> {
  const TactileSurfaceDecorator({
    this.cardBuilder,
    this.dialogBuilder,
    this.bottomSheetBuilder,
  });

  final TactileSurfaceBuilder? cardBuilder;
  final TactileSurfaceBuilder? dialogBuilder;
  final TactileSurfaceBuilder? bottomSheetBuilder;

  static Widget wrapCard(
    BuildContext context,
    Widget child, {
    ShapeBorder? shape,
  }) {
    final builder =
        Theme.of(context).extension<TactileSurfaceDecorator>()?.cardBuilder;
    return builder != null ? builder(context, child, shape) : child;
  }

  static Widget wrapDialog(
    BuildContext context,
    Widget child, {
    ShapeBorder? shape,
  }) {
    final builder =
        Theme.of(context).extension<TactileSurfaceDecorator>()?.dialogBuilder;
    return builder != null ? builder(context, child, shape) : child;
  }

  static Widget wrapBottomSheet(
    BuildContext context,
    Widget child, {
    ShapeBorder? shape,
  }) {
    final builder = Theme.of(context)
        .extension<TactileSurfaceDecorator>()
        ?.bottomSheetBuilder;
    return builder != null ? builder(context, child, shape) : child;
  }

  @override
  TactileSurfaceDecorator copyWith({
    TactileSurfaceBuilder? cardBuilder,
    TactileSurfaceBuilder? dialogBuilder,
    TactileSurfaceBuilder? bottomSheetBuilder,
  }) {
    return TactileSurfaceDecorator(
      cardBuilder: cardBuilder ?? this.cardBuilder,
      dialogBuilder: dialogBuilder ?? this.dialogBuilder,
      bottomSheetBuilder: bottomSheetBuilder ?? this.bottomSheetBuilder,
    );
  }

  @override
  TactileSurfaceDecorator lerp(
    covariant ThemeExtension<TactileSurfaceDecorator>? other,
    double t,
  ) {
    if (other is! TactileSurfaceDecorator) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}

/// Unified Musicoly tactile theme built on warm washi / obsidian surfaces,
/// vermilion primary seal accent, celadon secondary, and brass tertiary.
///
/// Replaces default Android Material blue-grey generated palettes with a
/// cohesive, crisp iOS-like tactile aesthetic across light and dark modes.
class MusicolyTheme {
  const MusicolyTheme._();

  // Warm washi light surface ladder
  static const Color _washiRailLight = Color(0xFFFAF7F0);
  static const Color _washiSurfaceLowLight = Color(0xFFF9F5EC);
  static const Color _washiSurfaceHighLight = Color(0xFFEFE9DC);
  static const Color _washiSurfaceHighestLight = Color(0xFFE7E0D0);
  static const Color _washiOutlineLight = Color(0xFFCFC7B8);
  static const Color _washiOutlineVariantLight = Color(0xFFE2DBD0);

  // Warm obsidian dark surface ladder
  static const Color _obsidianRailDark = Color(0xFF11100E);
  static const Color _obsidianSurfaceLowDark = Color(0xFF191815);
  static const Color _obsidianSurfaceHighDark = Color(0xFF25231F);
  static const Color _obsidianSurfaceHighestDark = Color(0xFF2E2B26);
  static const Color _obsidianOutlineDark = Color(0xFF4A453D);
  static const Color _obsidianOutlineVariantDark = Color(0xFF2E2A24);

  // Tactile accents
  static const Color defaultAccent = TactilePalette.vermilion;
  static const Color _vermilionDark = Color(0xFFE06B52);
  static const Color _celadonDark = Color(0xFF72A499);
  static const Color _brassDark = Color(0xFFD4AE6A);
  static const Color warmUmber = Color(0xFF5C5346);

  static ThemeData light({Color? seedColor}) {
    final accent = seedColor ?? defaultAccent;
    final onPrimary = _contrastText(accent);
    final primaryContainer = Color.lerp(TactilePalette.washiCardLight, accent, 0.14)!;
    final onPrimaryContainer = Color.lerp(TactilePalette.washiInkLight, accent, 0.55)!;

    final colorScheme = const ColorScheme.light().copyWith(
      brightness: Brightness.light,
      primary: accent,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: TactilePalette.celadon,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDCE8E4),
      onSecondaryContainer: const Color(0xFF1C3530),
      tertiary: TactilePalette.brass,
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFF2E6CE),
      onTertiaryContainer: const Color(0xFF3E2E10),
      error: const Color(0xFFB33A2E),
      onError: Colors.white,
      errorContainer: const Color(0xFFF7DCD9),
      onErrorContainer: const Color(0xFF4A1410),
      surface: TactilePalette.washiLight,
      onSurface: TactilePalette.washiInkLight,
      onSurfaceVariant: TactilePalette.washiMutedLight,
      surfaceContainerLowest: _washiRailLight,
      surfaceContainerLow: _washiSurfaceLowLight,
      surfaceContainer: TactilePalette.washiCardLight,
      surfaceContainerHigh: _washiSurfaceHighLight,
      surfaceContainerHighest: _washiSurfaceHighestLight,
      outline: _washiOutlineLight,
      outlineVariant: _washiOutlineVariantLight,
      shadow: const Color(0xFF2A241B),
      scrim: const Color(0xFF1A1611),
      inverseSurface: TactilePalette.obsidianCardDark,
      onInverseSurface: TactilePalette.obsidianInkDark,
      inversePrimary: _vermilionDark,
      surfaceTint: Colors.transparent,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: TactilePalette.washiLight,
    );
  }

  static ThemeData dark({Color? seedColor, bool amoledDark = false}) {
    final baseAccent = seedColor ?? defaultAccent;
    final accent = baseAccent == defaultAccent
        ? _vermilionDark
        : Color.lerp(baseAccent, Colors.white, 0.16)!;
    final onPrimary = _contrastText(accent);

    final bg = amoledDark ? Colors.black : TactilePalette.obsidianDark;
    final rail = amoledDark ? Colors.black : _obsidianRailDark;
    final card = amoledDark
        ? const Color(0xFF121110)
        : TactilePalette.obsidianCardDark;
    final surfaceLow = amoledDark ? const Color(0xFF0C0B0A) : _obsidianSurfaceLowDark;
    final surfaceHigh = amoledDark ? const Color(0xFF1C1B18) : _obsidianSurfaceHighDark;
    final surfaceHighest =
        amoledDark ? const Color(0xFF262420) : _obsidianSurfaceHighestDark;

    final primaryContainer = Color.lerp(card, accent, 0.22)!;
    final onPrimaryContainer = Color.lerp(accent, TactilePalette.obsidianInkDark, 0.55)!;

    final colorScheme = const ColorScheme.dark().copyWith(
      brightness: Brightness.dark,
      primary: accent,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: _celadonDark,
      onSecondary: const Color(0xFF0E211D),
      secondaryContainer: const Color(0xFF223632),
      onSecondaryContainer: const Color(0xFFC8E3DC),
      tertiary: _brassDark,
      onTertiary: const Color(0xFF2A1F0A),
      tertiaryContainer: const Color(0xFF3A2F1B),
      onTertiaryContainer: const Color(0xFFF0DFBC),
      error: const Color(0xFFE57368),
      onError: const Color(0xFF3E0F0A),
      errorContainer: const Color(0xFF4D1E19),
      onErrorContainer: const Color(0xFFF7D6D3),
      surface: bg,
      onSurface: TactilePalette.obsidianInkDark,
      onSurfaceVariant: TactilePalette.obsidianMutedDark,
      surfaceContainerLowest: rail,
      surfaceContainerLow: surfaceLow,
      surfaceContainer: card,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHighest,
      outline: _obsidianOutlineDark,
      outlineVariant: _obsidianOutlineVariantDark,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: TactilePalette.washiCardLight,
      onInverseSurface: TactilePalette.washiInkLight,
      inversePrimary: TactilePalette.vermilion,
      surfaceTint: Colors.transparent,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: bg,
    );
  }

  static Color _contrastText(Color background) {
    return background.computeLuminance() > 0.52
        ? TactilePalette.washiInkLight
        : Colors.white;
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBg,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final hairline = colorScheme.outlineVariant;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : hairline.withValues(alpha: 0.85),
        width: 1,
      ),
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      canvasColor: colorScheme.surface,
      dividerColor: hairline,
      splashFactory: InkRipple.splashFactory,
      splashColor: colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.09),
      highlightColor: colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.05),
      hoverColor: colorScheme.onSurface.withValues(alpha: isDark ? 0.05 : 0.04),
      extensions: const <ThemeExtension<dynamic>>[
        TactileSurfaceDecorator(),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface, size: 22),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(
        color: hairline,
        thickness: 0.75,
        space: 1,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        elevation: 0,
        useIndicator: true,
        indicatorColor: colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.12),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        selectedIconTheme: IconThemeData(color: colorScheme.primary, size: 22),
        unselectedIconTheme:
            IconThemeData(color: colorScheme.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: TextStyle(
          color: colorScheme.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.12),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        indicatorColor: colorScheme.primary,
        dividerColor: hairline,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 13.5),
        overlayColor: WidgetStatePropertyAll(
          colorScheme.primary.withValues(alpha: 0.08),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
            letterSpacing: -0.1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: colorScheme.surfaceContainer,
          foregroundColor: colorScheme.onSurface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: hairline, width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: hairline, width: 1),
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        selectedColor: colorScheme.primaryContainer,
        disabledColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        pressElevation: 0,
        checkmarkColor: colorScheme.onPrimaryContainer,
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(
              color: colorScheme.primary.withValues(alpha: isDark ? 0.45 : 0.35),
              width: 1,
            );
          }
          return BorderSide(color: hairline, width: 1);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHigh.withValues(
          alpha: isDark ? 0.72 : 0.65,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: hairline, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          side: BorderSide(color: hairline, width: 1),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: colorScheme.shadow.withValues(alpha: isDark ? 0.45 : 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: hairline, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: colorScheme.onInverseSurface,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerHighest,
        circularTrackColor: colorScheme.surfaceContainerHighest,
      ),
    );
  }
}
