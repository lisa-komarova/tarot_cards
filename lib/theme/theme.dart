import 'package:flutter/material.dart';

///theme for application
final lightTheme = ThemeData(
    fontFamily: 'Open Sans',
    primaryColor: Colors.white,
    textTheme: const TextTheme(
      headlineLarge:
          TextStyle(fontSize: 100, color: Color.fromRGBO(70, 11, 90, 1)),
      titleLarge: TextStyle(fontSize: 20.0, color: Colors.black),
      headlineSmall: TextStyle(fontSize: 6.0, color: Colors.purple),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(color: Colors.transparent),
    colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.purple)
        .copyWith(background: Colors.purple.shade100));

final ButtonStyle flatButtonStyle = TextButton.styleFrom(
  backgroundColor: Colors.grey.shade300,
  padding: const EdgeInsets.all(0),
);

class MainTitleStyle {
  static TextStyle mainTitle(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge!.copyWith(
        fontSize: 100,
        fontWeight: FontWeight.w700,
        color: const Color.fromRGBO(70, 11, 90, 1));
  }
}

class AppColors {
  // Backgrounds
  static const background = Color(0xFFF8F1FA);
  static const surface = Color(0xFFFEFEFE);
  static const surfaceSecondary = Color(0xFFFCF8FD);

  // Purple / Lavender
  static const primary = Color(0xFF780F9A);
  static const primaryDark = Color(0xFF5E017D);
  static const lavender = Color(0xFFE8D8F0);
  static const lavenderLight = Color(0xFFFFF3FF);
  static const lavenderActive = Color(0xFFE8D0F0);
  static const lavenderBorder = Color(0xFFE0D0F0);

  // Text
  static const textPrimary = Color(0xFF282030);
  static const textSecondary = Color(0xFF58535B);

  // Other
  static const cardYellow = Color(0xFFE8C850);
}