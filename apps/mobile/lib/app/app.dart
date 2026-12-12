import 'package:material_ui/material_ui.dart';

import '../features/recipes/presentation/recipe_suggestion_screen.dart';

class SlurryApp extends StatelessWidget {
  const SlurryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const canvas = Color(0xFFF6F1E8);
    const ink = Color(0xFF29251F);
    const coffee = Color(0xFF754B32);

    return MaterialApp(
      title: 'Slurry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: coffee,
          brightness: Brightness.light,
          surface: canvas,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: ink,
          displayColor: ink,
        ),
      ),
      home: const RecipeSuggestionScreen(),
    );
  }
}
