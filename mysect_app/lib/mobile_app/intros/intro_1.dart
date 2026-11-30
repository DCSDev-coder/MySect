import 'package:flutter/material.dart';
import '../authentication/slide_transition_route.dart';
import 'intro_2.dart';
import 'intro_page_shell.dart';

class Intro1Page extends StatelessWidget {
  const Intro1Page({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroPageShell(
      imageAsset: 'assets/incorporation.png',
      baseImageHeight: 200,
      title: 'Incorporation and\nCompany Secretary',
      description:
          'Get our help to meet tax compliance requirements and save your business from devastating tax issues.',
      currentIndex: 0,
      onNext: () {
        Navigator.of(context).push(
          SlideTransitionRoute(page: const Intro2Page()),
        );
      },
    );
  }
}
