import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/shell/loading_page.dart';
import 'widgets/app_responsive.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MySectSecretaryApp());
}

class MySectSecretaryApp extends StatelessWidget {
  final Widget? home;

  const MySectSecretaryApp({super.key, this.home});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mysect Secretary',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF062AAE),
          primary: const Color(0xFF062AAE),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        textTheme: AppResponsive.textTheme(Theme.of(context).textTheme),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return MediaQuery(
          data: AppResponsive.applyResponsiveTextScale(context),
          child: child,
        );
      },
      home: home ?? const LoadingPage(),
    );
  }
}
