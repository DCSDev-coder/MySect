import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Top safe-area spacer and optional trailing action (e.g. Skip on intros).
/// Logo and global notification bell have been removed so pages render full screen.
class AppTopHeader extends StatelessWidget {
  static const double horizontalPadding = 20.0;
  static const double titleBottomSpacing = 16.0;

  static TextStyle pageTitleStyle() => GoogleFonts.poppins(
        color: Colors.black,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      );

  final bool showNotificationBell;
  final VoidCallback? onNotificationTap;
  final Widget? trailing;
  final double logoWidth;

  const AppTopHeader({
    super.key,
    this.showNotificationBell = true,
    this.onNotificationTap,
    this.trailing,
    this.logoWidth = 56,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final elevatedTop = topPadding + 16.0;

    if (trailing == null) {
      return SizedBox(height: elevatedTop);
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 16.0,
        top: elevatedTop,
        right: 16.0,
        bottom: 4.0,
      ),
      child: SizedBox(
        height: 44.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [trailing!],
        ),
      ),
    );
  }
}
