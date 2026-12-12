import 'package:material_ui/material_ui.dart';

import '../../../widgets/slurry_wordmark.dart';
import '../domain/recipe_suggestion.dart';

class RecipeSuggestionScreen extends StatefulWidget {
  const RecipeSuggestionScreen({super.key});

  @override
  State<RecipeSuggestionScreen> createState() => _RecipeSuggestionScreenState();
}

class _RecipeSuggestionScreenState extends State<RecipeSuggestionScreen> {
  int _doseGrams = 20;
  RoastLevel _roastLevel = RoastLevel.medium;

  @override
  Widget build(BuildContext context) {
    final recipe = suggestRecipe(
      RecipeSuggestionInput(doseGrams: _doseGrams, roastLevel: _roastLevel),
    );

    return Scaffold(
      appBar: AppBar(
        title: const SlurryWordmark(),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'Brew something good.',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'A simple pour-over recipe, tuned to your coffee.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Coffee',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Roast',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        _buildRoastSelector(context),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Dose',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text('$_doseGrams g'),
                          ],
                        ),
                        MergeSemantics(
                          child: Semantics(
                            label: 'Coffee dose',
                            value: '$_doseGrams grams',
                            child: Slider(
                              min: RecipeSuggestionInput.minDoseGrams
                                  .toDouble(),
                              max: RecipeSuggestionInput.maxDoseGrams
                                  .toDouble(),
                              divisions:
                                  RecipeSuggestionInput.maxDoseGrams -
                                  RecipeSuggestionInput.minDoseGrams,
                              label: '$_doseGrams g',
                              semanticFormatterCallback: (value) =>
                                  '${value.round()} grams',
                              value: _doseGrams.toDouble(),
                              onChanged: (value) {
                                setState(() => _doseGrams = value.round());
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your recipe',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 20,
                          runSpacing: 12,
                          children: [
                            _RecipeMetric(
                              label: 'Coffee',
                              value: '${recipe.doseGrams} g',
                            ),
                            _RecipeMetric(
                              label: 'Water',
                              value: '${recipe.waterGrams} g',
                            ),
                            _RecipeMetric(
                              label: 'Ratio',
                              value: '1:${recipe.ratio.toStringAsFixed(1)}',
                            ),
                            _RecipeMetric(
                              label: 'Temperature',
                              value: '${recipe.temperatureCelsius}°C',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('Grind: ${recipe.grindGuidance}'),
                        const Divider(height: 28),
                        for (final step in recipe.steps)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(step.name),
                                if (step.waterGrams > 0)
                                  Text('+${step.waterGrams} g'),
                                Text('${step.durationSeconds}s'),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoastSelector(BuildContext context) {
    final isCompact =
        MediaQuery.sizeOf(context).width < 380 ||
        MediaQuery.textScalerOf(context).scale(16) > 20;
    if (isCompact) {
      return Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final roast in RoastLevel.values)
            ChoiceChip(
              label: Text(_roastLabel(roast)),
              selected: _roastLevel == roast,
              onSelected: (_) => setState(() => _roastLevel = roast),
            ),
        ],
      );
    }

    return SegmentedButton<RoastLevel>(
      segments: [
        for (final roast in RoastLevel.values)
          ButtonSegment(value: roast, label: Text(_roastLabel(roast))),
      ],
      selected: {_roastLevel},
      onSelectionChanged: (selection) {
        setState(() => _roastLevel = selection.first);
      },
    );
  }

  String _roastLabel(RoastLevel roast) => switch (roast) {
    RoastLevel.light => 'Light',
    RoastLevel.medium => 'Medium',
    RoastLevel.dark => 'Dark',
  };
}

class _RecipeMetric extends StatelessWidget {
  const _RecipeMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
