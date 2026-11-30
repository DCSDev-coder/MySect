import 'package:flutter/material.dart';
import '../authentication/slide_transition_route.dart';
import 'intro_3.dart';
import 'intro_page_shell.dart';

class Intro2Page extends StatelessWidget {
  const Intro2Page({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroPageShell(
      imageAsset: 'assets/accounting.png',
      baseImageHeight: 220,
      title: 'Accounting',
      description:
          'Trouble-free bookkeeping on the cloud to deliver timely accounts that suit your needs.',
      currentIndex: 1,
      onNext: () {
        Navigator.of(context).push(
          SlideTransitionRoute(page: const Intro3Page()),
        );
      },
    );
  }
}
