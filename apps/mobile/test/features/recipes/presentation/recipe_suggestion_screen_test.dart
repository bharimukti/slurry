import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:slurry/app/app.dart';
import 'package:slurry/features/recipes/domain/recipe_suggestion.dart';
import 'package:slurry/features/recipes/presentation/recipe_suggestion_screen.dart';

void main() {
  testWidgets('updates the brewing recipe when roast selection changes', (
    tester,
  ) async {
    await tester.pumpWidget(const SlurryApp());

    expect(find.byType(SegmentedButton<RoastLevel>), findsOneWidget);
    expect(find.text('330 g'), findsOneWidget);
    expect(find.text('92°C'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(find.text('310 g'), findsOneWidget);
    expect(find.text('90°C'), findsOneWidget);
  });

  testWidgets('announces the dose slider value in grams', (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(const SlurryApp());

    final slider = tester.getSemantics(find.byType(Slider));
    expect(slider.label, contains('Coffee dose'));
    expect(slider.value, '20 grams');
    semantics.dispose();
  });

  testWidgets('wraps roast choices at narrow width and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: RecipeSuggestionScreen(),
        ),
      ),
    );

    expect(find.byType(SegmentedButton<RoastLevel>), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(3));
    expect(tester.takeException(), isNull);

    final darkChoice = find.widgetWithText(ChoiceChip, 'Dark');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(darkChoice);
    await tester.pumpAndSettle();

    expect(find.text('310 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
