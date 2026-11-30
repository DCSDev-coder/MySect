import 'package:flutter/material.dart';
import '../authentication/login_page.dart';
import '../authentication/slide_transition_route.dart';
import 'intro_page_shell.dart';

class Intro3Page extends StatelessWidget {
  const Intro3Page({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroPageShell(
      imageAsset: 'assets/taxation.png',
      baseImageHeight: 220,
      title: 'Taxation',
      description:
          'Get your help to meet tax compliance requirements and save your business from devastating tax issues.',
      currentIndex: 2,
      onNext: () {
        Navigator.of(context).pushAndRemoveUntil(
          SlideTransitionRoute(page: const LoginPage()),
          (route) => false,
        );
      },
    );
  }
}
