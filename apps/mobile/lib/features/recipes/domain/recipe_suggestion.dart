enum RoastLevel { light, medium, dark }

class RecipeSuggestionInput {
  static const minDoseGrams = 8;
  static const maxDoseGrams = 60;

  RecipeSuggestionInput({required this.doseGrams, required this.roastLevel}) {
    if (doseGrams < minDoseGrams || doseGrams > maxDoseGrams) {
      throw ArgumentError.value(
        doseGrams,
        'doseGrams',
        'Dose must be between $minDoseGrams and $maxDoseGrams grams.',
      );
    }
  }

  final int doseGrams;
  final RoastLevel roastLevel;
}

class BrewStep {
  const BrewStep({
    required this.name,
    required this.waterGrams,
    required this.durationSeconds,
  });

  final String name;
  final int waterGrams;
  final int durationSeconds;
}

class RecipeSuggestion {
  RecipeSuggestion({
    required this.doseGrams,
    required this.waterGrams,
    required this.ratio,
    required this.temperatureCelsius,
    required this.grindGuidance,
    required List<BrewStep> steps,
  }) {
    if (doseGrams < RecipeSuggestionInput.minDoseGrams ||
        doseGrams > RecipeSuggestionInput.maxDoseGrams) {
      throw ArgumentError.value(doseGrams, 'doseGrams');
    }
    if (!ratio.isFinite || ratio <= 1) {
      throw ArgumentError.value(
        ratio,
        'ratio',
        'Ratio must be finite and above 1.',
      );
    }
    final expectedWaterGrams = (doseGrams * ratio).round();
    if (waterGrams != expectedWaterGrams) {
      throw ArgumentError.value(
        waterGrams,
        'waterGrams',
        'Water must match the dose and ratio.',
      );
    }
    if (steps.isEmpty ||
        steps.any(
          (step) =>
              step.name.trim().isEmpty ||
              step.waterGrams < 0 ||
              step.durationSeconds <= 0,
        )) {
      throw ArgumentError.value(
        steps,
        'steps',
        'Steps must be valid and timed.',
      );
    }
    final stepWaterGrams = steps.fold<int>(
      0,
      (total, step) => total + step.waterGrams,
    );
    if (stepWaterGrams != waterGrams) {
      throw ArgumentError.value(
        steps,
        'steps',
        'Step water must add up to the recipe water.',
      );
    }
    this.steps = List.unmodifiable(steps);
  }

  final int doseGrams;
  final int waterGrams;
  final double ratio;
  final int temperatureCelsius;
  final String grindGuidance;
  late final List<BrewStep> steps;
}

RecipeSuggestion suggestRecipe(RecipeSuggestionInput input) {
  final (ratio, temperature, grind) = switch (input.roastLevel) {
    RoastLevel.light => (16.0, 94, 'Medium-fine'),
    RoastLevel.medium => (16.5, 92, 'Medium'),
    RoastLevel.dark => (15.5, 90, 'Medium-coarse'),
  };
  final waterGrams = (input.doseGrams * ratio).round();
  final bloomGrams = input.doseGrams * 3;
  final remainingWater = waterGrams - bloomGrams;
  final firstPourGrams = remainingWater ~/ 2;
  final finalPourGrams = remainingWater - firstPourGrams;

  return RecipeSuggestion(
    doseGrams: input.doseGrams,
    waterGrams: waterGrams,
    ratio: ratio,
    temperatureCelsius: temperature,
    grindGuidance: grind,
    steps: [
      BrewStep(name: 'Bloom', waterGrams: bloomGrams, durationSeconds: 45),
      BrewStep(
        name: 'First pour',
        waterGrams: firstPourGrams,
        durationSeconds: 30,
      ),
      BrewStep(
        name: 'Final pour',
        waterGrams: finalPourGrams,
        durationSeconds: 30,
      ),
      const BrewStep(name: 'Drawdown', waterGrams: 0, durationSeconds: 90),
    ],
  );
}
