import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared responsive text scaling, typography tokens, and breakpoint helpers
/// (Flutter's equivalent of a global responsive stylesheet).
class AppResponsive {
  AppResponsive._();

  static const double _referenceMobileWidth = 390.0;

  // Centralized typography size tokens
  static const double fontTitleLarge = 18.0;
  static const double fontTitle = 15.0;
  static const double fontSubtitle = 13.5;
  static const double fontBody = 12.5;
  static const double fontBodySmall = 11.5;
  static const double fontCaption = 10.5;

  /// Global Poppins [TextTheme] wired into [ThemeData.textTheme] so screens
  /// using `Theme.of(context).textTheme.bodyMedium` etc. stay consistent.
  static TextTheme textTheme([TextTheme? base]) {
    final poppins = GoogleFonts.poppinsTextTheme(base);
    return poppins.copyWith(
      titleLarge: poppins.titleLarge?.copyWith(
        fontSize: fontTitleLarge,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: poppins.titleMedium?.copyWith(
        fontSize: fontTitle,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: poppins.titleSmall?.copyWith(
        fontSize: fontSubtitle,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: poppins.bodyLarge?.copyWith(fontSize: fontSubtitle),
      bodyMedium: poppins.bodyMedium?.copyWith(fontSize: fontBody),
      bodySmall: poppins.bodySmall?.copyWith(fontSize: fontBodySmall),
      labelSmall: poppins.labelSmall?.copyWith(fontSize: fontCaption),
    );
  }

  /// Computes a smooth text scale factor from the current viewport width.
  /// Narrow phones (<390px) scale down cleanly (min 0.82) to prevent overflow,
  /// while tablet/desktop widths cap at 1.08 so text stays balanced.
  static double textScaleForWidth(double width) {
    if (width <= 0) return 1.0;
    if (width < 600) {
      return (width / _referenceMobileWidth).clamp(0.82, 1.05);
    }
    if (width < 1024) {
      return 1.05;
    }
    return 1.08;
  }

  /// Returns a [MediaQueryData] whose [textScaler] automatically adapts to the
  /// viewport width while keeping accessibility scaling within safe bounds.
  static MediaQueryData applyResponsiveTextScale(BuildContext context) {
    final mq = MediaQuery.of(context);
    final widthScale = textScaleForWidth(mq.size.width);
    final systemScale = mq.textScaler.scale(1.0);
    final combined = (widthScale * systemScale).clamp(0.80, 1.25);
    return mq.copyWith(
      textScaler: TextScaler.linear(combined),
    );
  }

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 600 && w < 1024;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1024;
}
