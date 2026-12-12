import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../features/brew/presentation/brew_experience_screen.dart';

class SlurryApp extends StatelessWidget {
  const SlurryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const canvas = Color(0xFFF7F5EF);
    const ink = Color(0xFF302A25);
    const green = Color(0xFF526B57);

    return MaterialApp(
      title: 'slurry.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.light,
          surface: canvas,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: ink,
          displayColor: ink,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: canvas,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFEFA),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE3DED3)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: canvas,
          elevation: 0,
          indicatorColor: Colors.transparent,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? green
                  : const Color(0xFF777268),
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ),
      ),
      home: const BrewExperienceScreen(),
    );
  }
}
