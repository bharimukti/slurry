import 'package:material_ui/material_ui.dart';

import '../features/brew/presentation/brew_experience_screen.dart';

class SlurryApp extends StatelessWidget {
  const SlurryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const canvas = Color(0xFFF6F1E8);
    const ink = Color(0xFF29251F);
    const green = Color(0xFF526D55);

    return MaterialApp(
      title: 'Slurry',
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
          bodyColor: ink,
          displayColor: ink,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFBF8F2),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFEAE3D8)),
          ),
        ),
      ),
      home: const BrewExperienceScreen(),
    );
  }
}
