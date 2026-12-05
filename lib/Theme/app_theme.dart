import 'package:flutter/material.dart';

/// Par fondo/texto para chips y avisos pastel.
class Tone {
  const Tone(this.bg, this.fg);
  final Color bg, fg;
}

/// Tonos de apoyo del diseño. Se leen con `Theme.of(context).extension<AppTones>()!`.
@immutable
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.mint,
    required this.pink,
    required this.peach,
    required this.yellow,
    required this.red,
    required this.accentText,
  });

  final Tone mint, pink, peach, yellow, red;

  /// Morado/tono oscuro legible sobre fondos claros (enlaces, etiquetas de acento).
  final Color accentText;

  static const _light = AppTones(
    mint: Tone(Color(0xFFD7F3E6), Color(0xFF1F6B49)),
    pink: Tone(Color(0xFFFFD9EA), Color(0xFF8E2B5F)),
    peach: Tone(Color(0xFFFFE3CF), Color(0xFF8A4B16)),
    yellow: Tone(Color(0xFFFFF0C9), Color(0xFF7A5300)),
    red: Tone(Color(0xFFFFE3E3), Color(0xFF9A2B2B)),
    accentText: Color(0xFF6A4FB8),
  );

  static const _dark = AppTones(
    mint: Tone(Color(0xFF1F3D31), Color(0xFFB5E8D0)),
    pink: Tone(Color(0xFF4A2A3C), Color(0xFFFFC7E0)),
    peach: Tone(Color(0xFF4A3322), Color(0xFFFFD2B0)),
    yellow: Tone(Color(0xFF4A3F1C), Color(0xFFFFE4A0)),
    red: Tone(Color(0xFF4A2424), Color(0xFFFFC2C2)),
    accentText: Color(0xFFCDBBFA),
  );

  @override
  AppTones copyWith({Tone? mint, Tone? pink, Tone? peach, Tone? yellow, Tone? red, Color? accentText}) => AppTones(
        mint: mint ?? this.mint,
        pink: pink ?? this.pink,
        peach: peach ?? this.peach,
        yellow: yellow ?? this.yellow,
        red: red ?? this.red,
        accentText: accentText ?? this.accentText,
      );

  @override
  AppTones lerp(AppTones? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension AppThemeX on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Letra de los chips: morado pastel sin seleccionar y oscura sobre el fondo pastel al seleccionar.
  TextStyle chipLabel(bool selected) => TextStyle(
        fontWeight: FontWeight.w700,
        color: selected ? scheme.onPrimary : tones.accentText,
      );
  AppTones get tones => Theme.of(this).extension<AppTones>()!;
}

abstract final class AppTheme {
  static const pixelFont = 'PkmnPixel';

  /// Tema claro u oscuro a partir del color base (pastel) elegido en la personalización.
  static ThemeData build(int seed, Brightness brightness, {String font = 'default'}) {
    final base = ColorScheme.fromSeed(seedColor: Color(seed), brightness: brightness);
    final dark = brightness == Brightness.dark;
    final pixel = font == 'pixel';
    final hsl = HSLColor.fromColor(Color(seed));
    final scheme = base.copyWith(
      // Relleno pastel con texto oscuro (buen contraste) en lugar del tono medio por defecto.
      primary: dark ? hsl.withLightness(0.72).toColor() : Color(seed),
      onPrimary: const Color(0xFF2B2440),
      primaryContainer: dark
          ? hsl.withLightness(0.26).withSaturation(0.35).toColor()
          : hsl.withLightness(0.94).withSaturation(0.85).toColor(),
      onPrimaryContainer: dark ? hsl.withLightness(0.88).toColor() : hsl.withLightness(0.32).withSaturation(0.5).toColor(),
      // Modo claro: nada de blanco puro (cansa la vista); fondo lavanda suave y tarjetas un punto más claras.
      surface: dark ? const Color(0xFF1B1822) : hsl.withLightness(0.935).withSaturation(0.45).toColor(),
      surfaceContainerHigh: dark ? const Color(0xFF26222F) : hsl.withLightness(0.965).withSaturation(0.5).toColor(),
      surfaceContainerHighest: dark ? const Color(0xFF302B3B) : hsl.withLightness(0.89).withSaturation(0.4).toColor(),
    );

    final tones = dark ? AppTones._dark : AppTones._light;
    final typography = Typography.material2021();
    final text = typography.englishLike.merge(dark ? typography.white : typography.black).apply(
      bodyColor: dark ? const Color(0xFFEDE8F7) : const Color(0xFF2B2440),
      displayColor: dark ? const Color(0xFFEDE8F7) : const Color(0xFF2B2440),
      // La fuente pixel no trae letras con tilde ni ñ: esas salen con la fuente normal.
      fontFamily: pixel ? pixelFont : null,
      fontFamilyFallback: pixel ? const ['Roboto', 'sans-serif'] : null,
      fontSizeFactor: pixel ? 1.25 : 1,
    );

    return ThemeData(
      fontFamily: pixel ? pixelFont : null,
      fontFamilyFallback: pixel ? const ['Roboto', 'sans-serif'] : null,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [tones],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        // El foco del teclado se ve siempre: borde del morado de acento.
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tones.accentText, width: 2),
        ),
        floatingLabelStyle: TextStyle(color: tones.accentText, fontWeight: FontWeight.w700),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tones.accentText,
        selectionColor: scheme.primary.withValues(alpha: 0.4),
        selectionHandleColor: tones.accentText,
      ),
      // Misma idea de selección que los chips: relleno pastel con letra oscura; sin seleccionar, borde y letra morados.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? scheme.primary : Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? scheme.onPrimary : tones.accentText),
          side: WidgetStatePropertyAll(BorderSide(color: tones.accentText.withValues(alpha: 0.55))),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tones.accentText,
          side: BorderSide(color: tones.accentText.withValues(alpha: 0.55)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: tones.accentText)),
      tabBarTheme: TabBarThemeData(
        labelColor: tones.accentText,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        dividerColor: scheme.outlineVariant,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary, linearTrackColor: scheme.surfaceContainerHighest),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        indicatorColor: scheme.primaryContainer,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      chipTheme: ChipThemeData(
        side: WidgetStateBorderSide.resolveWith((states) => states.contains(WidgetState.selected)
            ? BorderSide.none
            : BorderSide(color: tones.accentText.withValues(alpha: 0.55))),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  static ThemeMode mode(String s) => switch (s) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
