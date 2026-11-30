import 'package:flutter/material.dart';
import 'auth_page_shell.dart';

class SlideTransitionRoute extends PageRouteBuilder {
  final Widget page;

  SlideTransitionRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final primaryCurve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final secondaryCurve = CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          final incomingScale = Tween<double>(
            begin: 0.97,
            end: 1.0,
          ).animate(primaryCurve);

          final outgoingFade = Tween<double>(
            begin: 1.0,
            end: 0.0,
          ).animate(secondaryCurve);

          return ValueListenableBuilder<bool>(
            valueListenable: AuthTransitionRoute.isTransitioning,
            builder: (context, isAuthTransitioning, _) {
              if (isAuthTransitioning &&
                  secondaryAnimation.status != AnimationStatus.dismissed) {
                return child;
              }
              return FadeTransition(
                opacity: outgoingFade,
                child: ScaleTransition(
                  scale: incomingScale,
                  child: FadeTransition(opacity: primaryCurve, child: child),
                ),
              );
            },
          );
        },
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 220),
      );
}
