import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/app_top_header.dart';

/// Custom page route for smooth transitions between Login, Signup, and Forgot Password.
/// Cross-fades the background illustration while the white input card drops down and rises back up.
class AuthTransitionRoute extends PageRouteBuilder {
  final Widget page;

  static final ValueNotifier<bool> isTransitioning = ValueNotifier<bool>(false);

  AuthTransitionRoute({required this.page})
    : super(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return child;
        },
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 480),
      );

  @override
  Animation<double> createAnimation() {
    final anim = super.createAnimation();
    anim.addStatusListener((status) {
      isTransitioning.value =
          status == AnimationStatus.forward ||
          status == AnimationStatus.reverse;
    });
    return anim;
  }
}

/// Shared layout shell for Login, Signup, and Forgot Password pages.
/// Keeps the background and illustration stationary when the keyboard opens,
/// and animates the illustration fade + card drop/rise during [AuthTransitionRoute].
class AuthPageShell extends StatelessWidget {
  final String illustrationAsset;
  final double illustrationTopSpace;
  final double illustrationHeight;
  final double illustrationBottomSpace;
  final Widget child;

  const AuthPageShell({
    super.key,
    required this.illustrationAsset,
    this.illustrationTopSpace = 12,
    this.illustrationHeight = 170,
    this.illustrationBottomSpace = 16,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.padding.bottom;
    final keyboardHeight = mediaQuery.viewInsets.bottom;
    final isKeyboardOpen = keyboardHeight > 0;
    final illustrationAreaHeight =
        illustrationTopSpace + illustrationHeight + illustrationBottomSpace;

    final route = ModalRoute.of(context);
    final isAuthRoute = route is AuthTransitionRoute;
    final primaryAnim = route?.animation ?? kAlwaysCompleteAnimation;
    final secondaryAnim =
        route?.secondaryAnimation ?? kAlwaysDismissedAnimation;

    final enterCardSlide =
        Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: primaryAnim,
            curve: const Interval(0.42, 1.0, curve: Curves.easeOutCubic),
            reverseCurve: const Interval(0.42, 1.0, curve: Curves.easeInCubic),
          ),
        );

    final enterIllustrationFade = CurvedAnimation(
      parent: primaryAnim,
      curve: const Interval(0.30, 0.85, curve: Curves.easeIn),
      reverseCurve: const Interval(0.30, 0.85, curve: Curves.easeOut),
    );

    final exitCardSlide =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0.0, 1.0)).animate(
          CurvedAnimation(
            parent: secondaryAnim,
            curve: const Interval(0.0, 0.50, curve: Curves.easeInCubic),
            reverseCurve: const Interval(0.0, 0.50, curve: Curves.easeOutCubic),
          ),
        );

    final exitIllustrationFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: secondaryAnim,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
        reverseCurve: const Interval(0.0, 0.55, curve: Curves.easeIn),
      ),
    );

    final enterBackgroundFade = CurvedAnimation(
      parent: primaryAnim,
      curve: const Interval(0.28, 0.55, curve: Curves.easeInOut),
      reverseCurve: const Interval(0.28, 0.55, curve: Curves.easeInOut),
    );

    final Widget scaffoldContent = Column(
      children: [
        const AppTopHeader(showNotificationBell: false),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = (constraints.maxHeight - keyboardHeight)
                  .clamp(0.0, constraints.maxHeight);
              final closedCardHeight =
                  (constraints.maxHeight - illustrationAreaHeight).clamp(
                    0.0,
                    constraints.maxHeight,
                  );
              final minCardHeight = (availableHeight - illustrationAreaHeight)
                  .clamp(0.0, availableHeight);
              final maxCardHeight = isKeyboardOpen
                  ? availableHeight
                  : closedCardHeight;

              return ValueListenableBuilder<bool>(
                valueListenable: AuthTransitionRoute.isTransitioning,
                builder: (context, isAuthTransitioning, _) {
                  final animateExit =
                      isAuthTransitioning &&
                      secondaryAnim.status != AnimationStatus.dismissed;

                  Widget illustration = Image.asset(
                    illustrationAsset,
                    height: illustrationHeight,
                  );
                  if (animateExit) {
                    illustration = FadeTransition(
                      opacity: exitIllustrationFade,
                      child: illustration,
                    );
                  }
                  if (isAuthRoute) {
                    illustration = FadeTransition(
                      opacity: enterIllustrationFade,
                      child: illustration,
                    );
                  }

                  Widget card = Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: keyboardHeight),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: minCardHeight,
                          maxHeight: maxCardHeight,
                        ),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                offset: Offset(0, -5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ),
                            child: SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: EdgeInsets.fromLTRB(
                                24.0,
                                24.0,
                                24.0,
                                24.0 + (isKeyboardOpen ? 0 : bottomInset),
                              ),
                              child: child,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );

                  if (animateExit) {
                    card = SlideTransition(
                      position: exitCardSlide,
                      child: card,
                    );
                  }
                  if (isAuthRoute) {
                    card = SlideTransition(
                      position: enterCardSlide,
                      child: card,
                    );
                  }

                  return Stack(
                    children: [
                      Positioned(
                        top: illustrationTopSpace,
                        left: 0,
                        right: 0,
                        child: Center(child: illustration),
                      ),
                      card,
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: isAuthRoute
            ? Colors.transparent
            : const Color(0xFFF9FAFB),
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            if (isAuthRoute)
              Positioned.fill(
                child: FadeTransition(
                  opacity: enterBackgroundFade,
                  child: const ColoredBox(color: Color(0xFFF9FAFB)),
                ),
              ),
            SafeArea(
              top: false,
              bottom: false,
              child: isAuthRoute
                  ? FadeTransition(
                      opacity: enterBackgroundFade,
                      child: scaffoldContent,
                    )
                  : scaffoldContent,
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary CTA button shared across the authentication screens.
class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF062AAE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
