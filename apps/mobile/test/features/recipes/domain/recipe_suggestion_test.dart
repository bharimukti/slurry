import 'package:flutter_test/flutter_test.dart';
import 'package:slurry/features/recipes/domain/recipe_suggestion.dart';

void main() {
  group('suggestRecipe', () {
    test('suggests a deterministic medium roast pour-over', () {
      final input = RecipeSuggestionInput(
        doseGrams: 20,
        roastLevel: RoastLevel.medium,
      );

      final first = suggestRecipe(input);
      final second = suggestRecipe(input);

      expect(first.waterGrams, 330);
      expect(first.ratio, 16.5);
      expect(first.temperatureCelsius, 92);
      expect(first.grindGuidance, 'Medium');
      expect(first.steps.map((step) => step.name), [
        'Bloom',
        'First pour',
        'Final pour',
        'Drawdown',
      ]);
      expect(first.steps.map((step) => step.durationSeconds), [45, 30, 30, 90]);
      expect(
        first.steps
            .map((step) => [step.name, step.waterGrams, step.durationSeconds])
            .toList(),
        second.steps
            .map((step) => [step.name, step.waterGrams, step.durationSeconds])
            .toList(),
      );
      expect(
        first.steps.fold<int>(0, (total, step) => total + step.waterGrams),
        first.waterGrams,
      );
    });

    test('uses the expected ratio, temperature, and grind for each roast', () {
      final light = suggestRecipe(
        RecipeSuggestionInput(doseGrams: 20, roastLevel: RoastLevel.light),
      );
      final medium = suggestRecipe(
        RecipeSuggestionInput(doseGrams: 20, roastLevel: RoastLevel.medium),
      );
      final dark = suggestRecipe(
        RecipeSuggestionInput(doseGrams: 20, roastLevel: RoastLevel.dark),
      );

      expect(light.ratio, 16);
      expect(light.waterGrams, 320);
      expect(light.temperatureCelsius, 94);
      expect(light.grindGuidance, 'Medium-fine');
      expect(medium.ratio, 16.5);
      expect(medium.waterGrams, 330);
      expect(medium.temperatureCelsius, 92);
      expect(medium.grindGuidance, 'Medium');
      expect(dark.ratio, 15.5);
      expect(dark.waterGrams, 310);
      expect(dark.temperatureCelsius, 90);
      expect(dark.grindGuidance, 'Medium-coarse');
    });

    test('supports dose boundaries and divides pours without losing water', () {
      for (final dose in [8, 60]) {
        final recipe = suggestRecipe(
          RecipeSuggestionInput(doseGrams: dose, roastLevel: RoastLevel.medium),
        );
        expect(
          recipe.steps.fold<int>(0, (total, step) => total + step.waterGrams),
          recipe.waterGrams,
        );
      }
    });

    test('rejects doses outside the supported range', () {
      expect(
        () => RecipeSuggestionInput(doseGrams: 7, roastLevel: RoastLevel.light),
        throwsArgumentError,
      );
      expect(
        () => RecipeSuggestionInput(doseGrams: 61, roastLevel: RoastLevel.dark),
        throwsArgumentError,
      );
    });
  });

  group('RecipeSuggestion invariants', () {
    test('rejects invalid ratio, ratio-water mismatch, and step totals', () {
      expect(() => _suggestion(ratio: double.infinity), throwsArgumentError);
      expect(() => _suggestion(waterGrams: 320), throwsArgumentError);
      expect(
        () => _suggestion(
          steps: const [
            BrewStep(name: 'Bloom', waterGrams: 100, durationSeconds: 45),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => _suggestion(
          steps: const [
            BrewStep(name: 'Bloom', waterGrams: 330, durationSeconds: 0),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('copies and protects the ordered brew steps', () {
      final sourceSteps = [
        const BrewStep(name: 'Bloom', waterGrams: 60, durationSeconds: 45),
        const BrewStep(name: 'Pour', waterGrams: 270, durationSeconds: 30),
      ];
      final suggestion = _suggestion(steps: sourceSteps);

      sourceSteps.clear();

      expect(suggestion.steps, hasLength(2));
      expect(
        () => suggestion.steps.add(
          const BrewStep(name: 'Extra', waterGrams: 0, durationSeconds: 1),
        ),
        throwsUnsupportedError,
      );
    });
  });
}

RecipeSuggestion _suggestion({
  double ratio = 16.5,
  int waterGrams = 330,
  List<BrewStep> steps = const [
    BrewStep(name: 'Bloom', waterGrams: 60, durationSeconds: 45),
    BrewStep(name: 'Pour', waterGrams: 270, durationSeconds: 30),
  ],
}) {
  return RecipeSuggestion(
    doseGrams: 20,
    waterGrams: waterGrams,
    ratio: ratio,
    temperatureCelsius: 92,
    grindGuidance: 'Medium',
    steps: steps,
  );
}
