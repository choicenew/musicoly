import 'package:flutter/material.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';

class ThemeAestheticConnector {
  static ThemeData buildThemeData(AestheticTokens tokens) {
    final baseTheme = tokens.isOledDark ? ThemeData.dark() : ThemeData.dark();
    return baseTheme.copyWith(
      scaffoldBackgroundColor: tokens.backgroundColor,
      primaryColor: tokens.primaryColor,
      cardColor: tokens.surfaceColor,
      colorScheme: ColorScheme.dark(
        primary: tokens.primaryColor,
        secondary: tokens.secondaryColor,
        surface: tokens.surfaceColor,
      ),
    );
  }
}
