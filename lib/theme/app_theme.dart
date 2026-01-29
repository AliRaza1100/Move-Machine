import 'package:flutter/material.dart';

class AppTheme {
  // Updated vibrant colors based on client feedback
  static const Color primaryColor = Color(0xFF9747FF); // Vibrant purple
  static const Color secondaryColor = Color(0xFFFF4D6D); // Bright pink
  static const Color accentColor = Color(0xFFFFD166); // Bright yellow
  static const Color backgroundColor = Color(0xFFB388FF); // Light purple
  static const Color cardColor = Color(0xFF8C61FF); // Medium purple
  static const Color textColor = Color(0xFFEDF2F4); // Off-white
  static const Color successColor = Color(0xFF06D6A0); // Bright teal
  static const Color errorColor = Color(0xFFEF476F); // Bright red
  static const Color warningColor = Color(0xFFFFC857); // Bright orange

  // Text styles with Google Fonts
  static TextStyle get headingStyle => TextStyle(
    fontFamily: "RubikBubbles",
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static TextStyle get gameHeadingStyle => TextStyle(
    fontFamily: "Bangers",
    fontSize: 36,
    color: accentColor,
    letterSpacing: 1.5,
  );

  static TextStyle get subheadingStyle =>
      TextStyle(fontFamily: "Fredoka", fontSize: 22, color: textColor);

  static TextStyle get bodyStyle => TextStyle(
    fontFamily: "ComicNeue",
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: textColor,
  );

  static TextStyle get captionStyle =>
      TextStyle(fontFamily: "ComicNeue", fontSize: 16, color: Colors.white);

  static TextStyle get buttonTextStyle =>
      TextStyle(fontFamily: "Fredoka", fontSize: 20, color: Colors.white);

  // Button styles
  static final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: secondaryColor,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 8,
    shadowColor: secondaryColor.withOpacity(0.5),
  );

  static final ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: accentColor,
    side: const BorderSide(color: accentColor, width: 3),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  // Card styles
  static final CardTheme cardTheme = CardTheme(
    color: cardColor,
    elevation: 8,
    shadowColor: primaryColor.withOpacity(0.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  );

  // App theme
  static final ThemeData gameTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      secondary: secondaryColor,
      error: errorColor,
      surface: cardColor,
      onSurface: textColor,
    ),
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: textColor,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: "Fredoka",
        fontSize: 24,
        color: textColor,
      ),
      iconTheme: const IconThemeData(color: textColor),
    ),
    textTheme: TextTheme(
      displayLarge: headingStyle,
      displayMedium: subheadingStyle,
      bodyLarge: bodyStyle,
      bodyMedium: bodyStyle,
      bodySmall: captionStyle,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
    outlinedButtonTheme: OutlinedButtonThemeData(style: secondaryButtonStyle),
    iconTheme: IconThemeData(color: accentColor, size: 28),
    dialogTheme: DialogThemeData(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: cardColor,
      contentTextStyle: bodyStyle,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
