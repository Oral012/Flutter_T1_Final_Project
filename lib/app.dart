import 'package:flutter/material.dart';
import 'ui/welcome_screen.dart';


class NutritionTrackingApp extends StatelessWidget {
  const NutritionTrackingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF006C48);

    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: Color(0xFFD1E3D9),
      ),
    );

    return MaterialApp(
      title: 'Verdant',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
        ).copyWith(
          primary: green,
          surface: Colors.white,
          onSurface: const Color(0xFF1B2B25),
          onPrimary: Colors.white,
        ),

        scaffoldBackgroundColor: Colors.white,

        // AppBar design
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          scrolledUnderElevation: 0,
          toolbarHeight: 72,
          titleTextStyle: TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF1B2B25),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // TextField design
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFEFF6F2),
          border: outline,
          enabledBorder: outline,
        ),

        // Card design
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        // Button design
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 52),
          ),
        ),
      ),

      // Mobile layout
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFFE6EFEA),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 390,
              ),
              child: child,
            ),
          ),
        );
      },

      // First screen
      home: const WelcomeScreen(),
    );
  }
}