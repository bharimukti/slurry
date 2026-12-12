import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:slurry/app/app.dart';
import 'package:slurry/features/recipes/domain/recipe_suggestion.dart';
import 'package:slurry/features/recipes/presentation/recipe_suggestion_screen.dart';

void main() {
  testWidgets('completes the bean-to-journal brew journey', (tester) async {
    await tester.pumpWidget(const SlurryApp());

    expect(find.text('Halo Beriti'), findsWidgets);
    await tester.tap(find.text('Beans'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up a brew'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Origami'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sweet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create my recipe'));
    await tester.pumpAndSettle();

    expect(find.text('30 g'), findsNWidgets(2));
    expect(find.text('510 g'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase coffee dose'));
    await tester.pumpAndSettle();
    expect(find.text('31 g'), findsNWidgets(2));
    expect(find.text('527 g'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start brewing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start timer'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:44'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:44'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:43'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start brewing'));
    await tester.pumpAndSettle();
    expect(find.text('00:43'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    final weightField = find.byType(TextField).first;
    await tester.enterText(weightField, '0');
    await tester.drag(find.byType(ListView), const Offset(0, 650));
    await tester.pumpAndSettle();
    for (var step = 0; step < 3; step++) {
      await tester.tap(find.text('Skip step'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Finish brew'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a whole number'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '220');
    await tester.drag(find.byType(ListView), const Offset(0, 650));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish brew'));
    await tester.pumpAndSettle();

    expect(find.text('How did it taste?'), findsOneWidget);
    await tester.tap(find.byTooltip('5 out of 5 stars'));
    await tester.enterText(
      find.byType(TextField).first,
      'Peach and jasmine, lovely finish.',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save this brew'));
    await tester.pumpAndSettle();

    expect(find.text('A cup worth remembering.'), findsOneWidget);
    await tester.tap(find.text('Open your journal'));
    await tester.pumpAndSettle();
    expect(find.text('Peach and jasmine, lovely finish.'), findsOneWidget);
    expect(find.text('Cup weight · 220 g'), findsOneWidget);
  });

  testWidgets('exposes the primary navigation accessibly', (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(const SlurryApp());

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Beans'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    final appTheme = tester
        .widget<MaterialApp>(find.byType(MaterialApp))
        .theme!;
    expect(appTheme.navigationBarTheme.indicatorColor, Colors.transparent);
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
