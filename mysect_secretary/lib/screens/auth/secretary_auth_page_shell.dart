import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SecretaryAuthPageShell extends StatelessWidget {
  final String illustrationAsset;
  final double illustrationHeight;
  final double illustrationBottomSpace;
  final Widget child;

  const SecretaryAuthPageShell({
    super.key,
    required this.illustrationAsset,
    this.illustrationHeight = 170,
    this.illustrationBottomSpace = 16,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final topInset = mediaQuery.padding.top;
    final bottomInset = mediaQuery.padding.bottom;
    final isKeyboardOpen = mediaQuery.viewInsets.bottom > 0;
    final isNonPhone = screenSize.width >= 600 && screenSize.height >= 550;
    final isLandscape = screenSize.width > screenSize.height;
    final effectiveIllustrationHeight = isNonPhone
        ? illustrationHeight *
            (isLandscape
                ? (screenSize.height < 760 ? 1.2 : 1.45)
                : 1.3)
        : illustrationHeight;

    Widget buildIllustration() {
      return Image.asset(
        illustrationAsset,
        height: effectiveIllustrationHeight,
        fit: BoxFit.contain,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        top: false,
        bottom: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (isNonPhone) {
                final card = ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 480,
                  ),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 28,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 32.0,
                      vertical: isLandscape ? 24.0 : 32.0,
                    ),
                    child: child,
                  ),
                );

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isLandscape ? 32.0 : 24.0,
                          topInset + 16.0,
                          isLandscape ? 32.0 : 24.0,
                          20.0 + (isKeyboardOpen ? 0 : bottomInset),
                        ),
                        child: isLandscape
                            ? ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 880,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 28,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(
                                          flex: 5,
                                          child: Container(
                                            color: const Color(0xFFF8FAFC),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 32,
                                              vertical: 32,
                                            ),
                                            child: Center(
                                              child: buildIllustration(),
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 1,
                                          color: Colors.grey.shade100,
                                        ),
                                        Expanded(
                                          flex: 6,
                                          child: Container(
                                            color: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 36,
                                              vertical: 32,
                                            ),
                                            child: Center(
                                              child: ConstrainedBox(
                                                constraints: const BoxConstraints(
                                                  maxWidth: 360,
                                                ),
                                                child: child,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  buildIllustration(),
                                  SizedBox(
                                    height: illustrationBottomSpace * 1.25,
                                  ),
                                  card,
                                ],
                              ),
                      ),
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        SizedBox(height: topInset + 16.0),
                        SizedBox(
                          height: (constraints.maxHeight * 0.10)
                              .clamp(32.0, 90.0),
                        ),
                        buildIllustration(),
                        SizedBox(height: illustrationBottomSpace),
                        Expanded(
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
                            child: Padding(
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
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Shared full-width primary action button for secretary auth screens matching
/// the customer app's button height, radius, and typography.
class SecretaryAuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const SecretaryAuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF062AAE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : Text(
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
