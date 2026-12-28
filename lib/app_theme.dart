import 'package:flutter/material.dart';

abstract final class Lagune {
  static const background = Color(0xfff5f9f8);
  static const ink = Color(0xff112f2d);
  static const muted = Color(0xff56706b);
  static const primary = Color(0xff007768);
  static const dark = Color(0xff093e37);
  static const line = Color(0xffdae7e2);
  static const mint = Color(0xffd9f4ea);
  static const rose = Color(0xffce4565);
  static const red = Color(0xffac3444);
  static const white = Colors.white;
  static const heading = TextStyle(
    fontSize: 30,
    height: 1.14,
    letterSpacing: -1.25,
    fontWeight: FontWeight.w800,
    color: ink,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.18,
    letterSpacing: -.68,
    fontWeight: FontWeight.w800,
    color: ink,
  );
  static const item = TextStyle(
    fontSize: 16,
    height: 1.25,
    letterSpacing: -.35,
    fontWeight: FontWeight.w700,
    color: ink,
  );
  static const text = TextStyle(fontSize: 14, height: 1.5, color: muted);
  static const caption = TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: muted,
  );
  static const eyebrow = TextStyle(
    fontSize: 11,
    height: 1.4,
    letterSpacing: .9,
    fontWeight: FontWeight.w800,
    color: primary,
  );
  static const button = TextStyle(
    fontSize: 14,
    letterSpacing: -.15,
    fontWeight: FontWeight.w700,
  );
  static const shadow = BoxShadow(
    color: Color(0x09143c33),
    blurRadius: 16,
    offset: Offset(0, 5),
  );
  static double inset(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360 ? 15 : 20;
  static RoundedRectangleBorder shape([
    double radius = 20,
    Color color = line,
  ]) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
    side: BorderSide(color: color),
  );
  static BoxDecoration panel({
    Color color = white,
    Color border = line,
    double radius = 20,
    bool shadowed = true,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: border),
    boxShadow: shadowed ? const [shadow] : null,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    final colors = ColorScheme.fromSeed(
      seedColor: Lagune.primary
    ).copyWith( primary: Lagune.primary,
      onPrimary: Colors.white,
      primaryContainer: Lagune.mint,
      onPrimaryContainer: Lagune.dark,
      secondary: Lagune.primary,
      secondaryContainer: Lagune.mint,
      onSecondaryContainer: Lagune.dark,
      tertiary: Lagune.dark,
      surface: Colors.white,
      onSurface: Lagune.ink,
      onSurfaceVariant: Lagune.muted,
      surfaceContainerHighest: Lagune.background,
      surfaceTint: Colors.transparent,
      outline: Lagune.muted,
      outlineVariant: Lagune.line,
      error: Lagune.red,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: 'DM Sans',
    );

    OutlineInputBorder border(Color c, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: width),
        );
        
    return base.copyWith(
      primaryColor: Lagune.primary,
      scaffoldBackgroundColor: Lagune.background,
      textTheme: base.textTheme
          .copyWith(
            headlineSmall: Lagune.heading,
            titleLarge: Lagune.title,
            titleMedium: Lagune.item,
            labelLarge: Lagune.button,
            bodyMedium: Lagune.text.copyWith(color: Lagune.ink),
          )
          .apply(fontFamily: 'DM Sans'),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Lagune.background,
        foregroundColor: Lagune.ink,
        titleTextStyle: TextStyle(
          fontFamily: 'DM Sans',
          color: Lagune.ink,
          fontWeight: FontWeight.w800,
          fontSize: 18,
          letterSpacing: -.55,
        ),
        toolbarHeight: 64,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: Lagune.shape(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        titleTextStyle: Lagune.title.copyWith(fontFamily: 'DM Sans'),
        contentTextStyle: Lagune.text.copyWith(fontFamily: 'DM Sans'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        iconColor: Lagune.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Lagune.dark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        prefixIconColor: Lagune.muted,
        suffixIconColor: Lagune.muted,
        labelStyle: const TextStyle(fontSize: 14, color: Lagune.muted),
        hintStyle: const TextStyle(fontSize: 14, color: Lagune.muted),
        border: border(Lagune.line),
        enabledBorder: border(Lagune.line),
        focusedBorder: border(Lagune.primary, 1.6),
        errorBorder: border(Lagune.red),
        focusedErrorBorder: border(Lagune.red, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: Lagune.button.copyWith(fontFamily: 'DM Sans'),
          backgroundColor: Lagune.primary,
          foregroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          backgroundColor: Colors.white,
          side: const BorderSide(color: Lagune.line),
          textStyle: Lagune.button.copyWith(fontFamily: 'DM Sans'),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: Lagune.button.copyWith(
            fontFamily: 'DM Sans',
            fontSize: 13,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Lagune.line, thickness: 1),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        backgroundColor: Lagune.mint,
        side: BorderSide.none,
        labelStyle: Lagune.caption.copyWith(
          color: Lagune.primary,
          fontFamily: 'DM Sans',
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: Lagune.primary,
        linearTrackColor: Lagune.line,
      ),
    );
  }
}
    
//     return ThemeData(
//       useMaterial3: true,
//       colorScheme: colorScheme,
//       appBarTheme: AppBarTheme(
//         centerTitle: false,
//         backgroundColor: colorScheme.surface,
//         foregroundColor: colorScheme.onSurface,
//         elevation: 0,
//       ),
//       cardTheme: CardThemeData(
//         elevation: 1,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         filled: true,
//       ),
//     );
//   }
// }