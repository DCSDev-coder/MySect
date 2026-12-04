import 'package:flutter/material.dart';
import 'mobile_app/intros/intro_1.dart';
import 'mobile_app/splash/loading_page.dart';
import 'mobile_app/widgets/app_responsive.dart';

void main() {
  runApp(const MySectApp());
}

class MySectApp extends StatelessWidget {
  const MySectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MySect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF062AAE)),
        textTheme: AppResponsive.textTheme(),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.fixed,
          backgroundColor: Color(0xFF062AAE),
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return MediaQuery(
          data: AppResponsive.applyResponsiveTextScale(context),
          child: child,
        );
      },
      home: const LoadingPage(
        nextPage: Intro1Page(),
      ),
    );
  }
}
