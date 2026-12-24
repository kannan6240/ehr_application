import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColor {
  AppColor._(); // Private constructor to prevent instantiation

  static const Color primaryColor = Color(0xFF1B3F69);
  static const Color secondaryColor = Color.fromARGB(255, 216, 239, 255);
  static const Color tertiaryColor = Color(0xFF7E98B7);
  static const Color brandColor = Color(0xFF288EE2);
  static const Color brandSecondaryColor = Color(0xFF255A98);
  static const Color menuIconColor = Color(0xff4F5B76);

  static const Color textColorDark = Color(0xFF0C0C0C);
  static const Color textColorGrey = Color(0xFF4A4A4A);
  static const Color textColorLight = Color(0xFFB7B9BC);

  static const Color formFieldColor = Color(0xFFB6B8BB);
  static const Color dropZoneColor = Color(0xFFF4F3F9);

  static const Color uiLightGrey = Color(0xFFDBDBDB);
}

class AppSize {
  AppSize._();

  static const double headerHeight = 60;
  static const double filterbarHeight = 48;

  static double sidebarWidth(BuildContext context) {
    return MediaQuery.of(context).size.width * .2;
  }

  static double bodyHeightMinusHeader(BuildContext context) {
    return MediaQuery.of(context).size.height - headerHeight;
  }

  static double bodyWidthExcludingSidebar(BuildContext context) {
    return MediaQuery.of(context).size.width * .8;
  }

  static double fullWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }
}

class AppSpacing {
  AppSpacing._();

  static const double four = 4;
  static const double eight = 8;
  static const double twelve = 12;
  static const double sixteen = 16;
  static const double twenty = 20;
  static const double twentyFour = 24;
  static const double fourtyEight = 48;
}

ThemeData primaryTheme = ThemeData(
  fontFamily: 'DMSans',
  textTheme: GoogleFonts.dmSansTextTheme(),
  checkboxTheme: CheckboxThemeData(
    checkColor: WidgetStateColor.resolveWith((states) => Colors.white),
    fillColor: WidgetStateProperty.resolveWith(
      (states) {
        return states.contains(WidgetState.selected)
            ? AppColor.primaryColor
            : Colors.white;
      },
    ),
    shape: SmoothRectangleBorder(
      borderRadius: SmoothBorderRadius(
        cornerRadius: 6,
        cornerSmoothing: .6,
      ),
    ),
    side: BorderSide(
        color: AppColor.tertiaryColor, width: 2, style: BorderStyle.solid),
  ),
  iconButtonTheme: IconButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(Colors.white),
      foregroundColor: WidgetStatePropertyAll(AppColor.menuIconColor),
      iconColor: WidgetStatePropertyAll(AppColor.menuIconColor),
      iconSize: WidgetStatePropertyAll(20),
    ),
  ),
  chipTheme: ChipThemeData(
      backgroundColor: Colors.amber.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.amber.shade400),
      ),
      deleteIconColor: Colors.amber.shade700),
  colorSchemeSeed: AppColor.primaryColor,
);
