import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:slurry/app/app.dart';
import 'package:slurry/features/recipes/presentation/recipe_suggestion_screen.dart';
import 'package:slurry/widgets/slurry_top_bar.dart';
import 'package:slurry/widgets/slurry_wordmark.dart';

void main() {
  testWidgets('uses the shared top bar and preserves journal workflow', (
    tester,
  ) async {
    await tester.pumpWidget(const SlurryApp());
    _expectWordmark(tester);
    expect(find.text('Saturday, 24 October'), findsOneWidget);
    expect(tester.getSize(find.byType(SlurryTopBar)).height, 56);

    for (final tab in ['Beans', 'Settings']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      _expectWordmark(tester);
      expect(tester.getSize(find.byType(SlurryTopBar)).height, 56);
    }

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Brew journal'), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.byTooltip('More journal options'), findsOneWidget);
    expect(find.text('Your coffee journal'), findsOneWidget);
    expect(tester.getSize(find.byType(SlurryTopBar)).height, 56);
    expect(find.text('slurry.'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Saturday, 24 October'), findsOneWidget);
    await tester.tap(find.text('Brew now'));
    await tester.pumpAndSettle();
    expect(find.text('Your coffee'), findsOneWidget);
    expect(find.text('slurry.'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: RecipeSuggestionScreen()));
    _expectWordmark(tester);
  });

  testWidgets(
    'keeps Add beans reachable above fixed navigation on short screens',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const SlurryApp());
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -650));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add beans'));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.text('Add beans')).bottom,
        lessThan(tester.getRect(find.byType(NavigationBar)).top),
      );
      await tester.tap(find.text('Add beans'));
      await tester.pumpAndSettle();
      expect(find.text('Set up a brew'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders the exact Figma Home copy and shelf data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 983);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SlurryApp());
    await tester.pumpAndSettle();

    expect(find.text('GOOD MORNING, ALEX'), findsOneWidget);
    expect(find.text('Make room for\na good cup.'), findsOneWidget);
    expect(find.text('One coffee. A little curiosity.'), findsOneWidget);
    expect(find.text('Brew now'), findsOneWidget);
    expect(find.text('BREW IN PROGRESS'), findsOneWidget);
    expect(find.text('Halo Beriti · V60'), findsOneWidget);
    expect(find.text('Pour 2 of 3 · 142 / 300 g'), findsOneWidget);
    expect(find.text('01:04'), findsOneWidget);
    expect(find.text('Resume brew'), findsOneWidget);
    expect(find.text('On your shelf'), findsOneWidget);
    expect(find.text('142 g remaining'), findsOneWidget);
    expect(find.text('12 days off roast'), findsOneWidget);
    expect(
      find.text('Printed notes: bergamot, peach, black tea'),
      findsOneWidget,
    );
    expect(find.text('2 recipes · Explore coffee'), findsOneWidget);
    expect(find.text('Add beans'), findsOneWidget);
    expect(
      tester.getRect(find.text('Add beans')).bottom,
      lessThan(tester.getRect(find.byType(NavigationBar)).top),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/halo-beriti-coffee-bag.jpg',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('home actions keep the existing brew and beans routes', (
    tester,
  ) async {
    await tester.pumpWidget(const SlurryApp());

    await tester.tap(find.text('Brew now'));
    await tester.pumpAndSettle();
    expect(find.text('Your coffee'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beans'));
    await tester.pumpAndSettle();
    expect(find.text('Set up a brew'), findsOneWidget);
  });
}

void _expectWordmark(WidgetTester tester) {
  expect(find.text('slurry.'), findsOneWidget);
  final text = tester.widget<Text>(find.text('slurry.'));
  expect(text.style?.fontFamily, 'Lora');
  expect(text.style?.fontSize, SlurryWordmark.headerSize);
  expect(text.style?.fontWeight, FontWeight.w400);
  expect(text.style?.color, const Color(0xFF302A25));
}
