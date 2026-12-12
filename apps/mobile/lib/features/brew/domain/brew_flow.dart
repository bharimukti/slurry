import '../../recipes/domain/recipe_suggestion.dart';

enum BrewMethod { v60, origami, switchDripper }

enum TasteDirection { bright, balanced, sweet }

enum BrewPage { home, beans, journal, settings, setup, recipe, timer, reflection, saved }

class CoffeeBean {
  const CoffeeBean({
    required this.name,
    required this.origin,
    required this.process,
    required this.roast,
    required this.notes,
  });

  final String name;
  final String origin;
  final String process;
  final String roast;
  final String notes;

  static const haloBeriti = CoffeeBean(
    name: 'Halo Beriti',
    origin: 'Yirgacheffe, Ethiopia',
    process: 'Washed',
    roast: 'Light roast',
    notes: 'Jasmine · bergamot · peach',
  );
}

class BrewJournalEntry {
  const BrewJournalEntry({
    required this.beanName,
    required this.method,
    required this.dateLabel,
    required this.doseGrams,
    required this.waterGrams,
    required this.rating,
    required this.note,
    this.brewWeightGrams,
  });

  final String beanName;
  final BrewMethod method;
  final String dateLabel;
  final int doseGrams;
  final int waterGrams;
  final int rating;
  final String note;
  final int? brewWeightGrams;
}

class BrewFlowState {
  BrewFlowState() {
    resetForNewBrew();
  }

  static const minBrewWeightGrams = 1;
  static const maxBrewWeightGrams = 1000;

  static final seedJournal = <BrewJournalEntry>[
    const BrewJournalEntry(
      beanName: 'Kii AA',
      method: BrewMethod.v60,
      dateLabel: 'Yesterday',
      doseGrams: 18,
      waterGrams: 288,
      rating: 4,
      note: 'Sweet and clean, a little citrus.',
      brewWeightGrams: 260,
    ),
    const BrewJournalEntry(
      beanName: 'Halo Beriti',
      method: BrewMethod.origami,
      dateLabel: 'Monday',
      doseGrams: 15,
      waterGrams: 240,
      rating: 5,
      note: 'Lovely peach and jasmine.',
      brewWeightGrams: 218,
    ),
  ];

  BrewPage page = BrewPage.home;
  BrewMethod method = BrewMethod.v60;
  TasteDirection taste = TasteDirection.balanced;
  int servings = 1;
  late RecipeSuggestion recipe;
  int rating = 0;
  String reflection = '';
  int? brewWeightGrams;
  BrewJournalEntry? savedEntry;
  final List<BrewJournalEntry> journal = List.of(seedJournal);

  void resetForNewBrew() {
    method = BrewMethod.v60;
    taste = TasteDirection.balanced;
    servings = 1;
    recipe = _buildRecipe(
      doseGrams: 15,
      ratio: 16.5,
      roast: RoastLevel.medium,
    );
    rating = 0;
    reflection = '';
    brewWeightGrams = null;
    savedEntry = null;
  }

  void configure({
    BrewMethod? method,
    TasteDirection? taste,
    int? servings,
  }) {
    if (method != null) this.method = method;
    if (taste != null) this.taste = taste;
    if (servings != null) {
      if (servings < 1 || servings > 4) {
        throw ArgumentError.value(servings, 'servings');
      }
      this.servings = servings;
    }

    final dose = 15 * this.servings;
    final roast = switch (this.taste) {
      TasteDirection.bright => RoastLevel.light,
      TasteDirection.balanced => RoastLevel.medium,
      TasteDirection.sweet => RoastLevel.dark,
    };
    final ratio = switch (this.taste) {
      TasteDirection.bright => 16.0,
      TasteDirection.balanced => 16.5,
      TasteDirection.sweet => 17.0,
    };
    recipe = _buildRecipe(doseGrams: dose, ratio: ratio, roast: roast);
  }

  void editRecipe({int? doseGrams, double? ratio}) {
    final dose = doseGrams ?? recipe.doseGrams;
    final newRatio = ratio ?? recipe.ratio;
    recipe = _buildRecipe(
      doseGrams: dose,
      ratio: newRatio,
      roast: switch (taste) {
        TasteDirection.bright => RoastLevel.light,
        TasteDirection.balanced => RoastLevel.medium,
        TasteDirection.sweet => RoastLevel.dark,
      },
    );
  }

  BrewJournalEntry save({required String dateLabel}) {
    final previousEntry = savedEntry;
    if (previousEntry != null) return previousEntry;
    if (rating < 1 || rating > 5) {
      throw StateError('Choose a rating before saving your brew.');
    }
    final weight = brewWeightGrams;
    if (weight != null &&
        (weight < minBrewWeightGrams || weight > maxBrewWeightGrams)) {
      throw ArgumentError.value(
        weight,
        'brewWeightGrams',
        'Brew weight must be between $minBrewWeightGrams and '
            '$maxBrewWeightGrams grams.',
      );
    }
    final entry = BrewJournalEntry(
      beanName: CoffeeBean.haloBeriti.name,
      method: method,
      dateLabel: dateLabel,
      doseGrams: recipe.doseGrams,
      waterGrams: recipe.waterGrams,
      rating: rating,
      note: reflection.trim(),
      brewWeightGrams: brewWeightGrams,
    );
    journal.insert(0, entry);
    savedEntry = entry;
    return entry;
  }
}

RecipeSuggestion _buildRecipe({
  required int doseGrams,
  required double ratio,
  required RoastLevel roast,
}) {
  final standard = suggestRecipe(
    RecipeSuggestionInput(doseGrams: doseGrams, roastLevel: roast),
  );
  final water = (doseGrams * ratio).round();
  final bloom = doseGrams * 3;
  final remaining = water - bloom;
  final firstPour = remaining ~/ 2;
  return RecipeSuggestion(
    doseGrams: doseGrams,
    waterGrams: water,
    ratio: ratio,
    temperatureCelsius: standard.temperatureCelsius,
    grindGuidance: standard.grindGuidance,
    steps: [
      BrewStep(name: 'Bloom', waterGrams: bloom, durationSeconds: 45),
      BrewStep(name: 'First pour', waterGrams: firstPour, durationSeconds: 30),
      BrewStep(
        name: 'Final pour',
        waterGrams: remaining - firstPour,
        durationSeconds: 30,
      ),
      const BrewStep(name: 'Drawdown', waterGrams: 0, durationSeconds: 90),
    ],
  );
}

class BrewTimer {
  BrewTimer(List<BrewStep> steps)
    : _durations = List.unmodifiable(steps.map((step) => step.durationSeconds)),
      remainingSeconds = steps.first.durationSeconds;

  final List<int> _durations;
  int stepIndex = 0;
  int remainingSeconds;
  bool isRunning = false;
  bool isPaused = false;

  bool get isComplete => stepIndex == _durations.length - 1 && remainingSeconds == 0;
  bool get canAdvance => remainingSeconds == 0 && stepIndex < _durations.length - 1;

  void start() {
    if (remainingSeconds > 0) {
      isRunning = true;
      isPaused = false;
    }
  }

  void pause() {
    if (isRunning) {
      isRunning = false;
      isPaused = true;
    }
  }

  void resume() {
    if (isPaused && remainingSeconds > 0) {
      isRunning = true;
      isPaused = false;
    }
  }

  void tick() {
    if (!isRunning || remainingSeconds == 0) return;
    remainingSeconds--;
    if (remainingSeconds == 0) isRunning = false;
  }

  void advance() {
    if (!canAdvance) return;
    stepIndex++;
    remainingSeconds = _durations[stepIndex];
    isPaused = false;
  }
}
