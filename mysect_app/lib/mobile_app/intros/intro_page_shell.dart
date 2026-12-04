import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class IntroPageShell extends StatelessWidget {
  final String imageAsset;
  final double baseImageHeight;
  final String title;
  final String description;
  final int currentIndex;
  final VoidCallback onNext;

  const IntroPageShell({
    super.key,
    required this.imageAsset,
    required this.baseImageHeight,
    required this.title,
    required this.description,
    required this.currentIndex,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWideLandscape = size.width > size.height && size.width >= 900;
    final isLargePortrait = size.width >= 700 && size.height >= 900;

    final double imageScale;
    final double titleFontSize;
    final double descFontSize;

    if (isLargePortrait) {
      imageScale = 1.6;
      titleFontSize = 30;
      descFontSize = 18;
    } else if (isWideLandscape) {
      imageScale = 1.25;
      titleFontSize = 26;
      descFontSize = 16;
    } else {
      imageScale = 1.0;
      titleFontSize = 20;
      descFontSize = 14;
    }

    final displayTitle = isWideLandscape ? title.replaceAll('\n', ' ') : title;
    final imageHeight = baseImageHeight * imageScale;
    final buttonSize = isLargePortrait ? 60.0 : 52.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWideLandscape ? 64 : 28,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              imageAsset,
                              height: imageHeight,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: isWideLandscape ? 24 : 36),
                            Text(
                              displayTitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF062AAE),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              description,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: descFontSize,
                                color: Colors.grey[700],
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (currentIndex > 0)
                              GestureDetector(
                                onTap: () => Navigator.of(context).maybePop(),
                                child: Container(
                                  width: buttonSize,
                                  height: buttonSize,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.chevron_left_rounded,
                                    color: Color(0xFF062AAE),
                                    size: 28,
                                  ),
                                ),
                              )
                            else
                              SizedBox(width: buttonSize, height: buttonSize),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(3, (index) {
                                final isActive = index == currentIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  width: isActive ? 24 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? const Color(0xFF062AAE)
                                        : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                            GestureDetector(
                              onTap: onNext,
                              child: Container(
                                width: buttonSize,
                                height: buttonSize,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF062AAE),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}
