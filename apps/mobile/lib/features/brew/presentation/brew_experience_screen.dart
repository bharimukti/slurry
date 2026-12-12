import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../recipes/domain/recipe_suggestion.dart';
import '../domain/brew_flow.dart';

class BrewExperienceScreen extends StatefulWidget {
  const BrewExperienceScreen({super.key});

  @override
  State<BrewExperienceScreen> createState() => _BrewExperienceScreenState();
}

class _BrewExperienceScreenState extends State<BrewExperienceScreen>
    with WidgetsBindingObserver {
  final BrewFlowState _flow = BrewFlowState();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _reflectionController = TextEditingController();
  late BrewTimer _timer;
  RecipeSuggestion? _timerRecipe;
  Timer? _ticker;
  String? _weightError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = BrewTimer(_flow.recipe.steps);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_timer.isRunning) _pauseTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _weightController.dispose();
    _reflectionController.dispose();
    super.dispose();
  }

  void _go(BrewPage page) {
    if (_flow.page == BrewPage.timer && page != BrewPage.timer) {
      _timer.pause();
      _ticker?.cancel();
      _ticker = null;
    }
    setState(() => _flow.page = page);
  }

  void _beginFreshBrew() {
    _ticker?.cancel();
    _ticker = null;
    _flow.resetForNewBrew();
    _weightController.clear();
    _reflectionController.clear();
    _weightError = null;
    _timer = BrewTimer(_flow.recipe.steps);
    _timerRecipe = _flow.recipe;
    _go(BrewPage.setup);
  }

  void _startTimer() {
    _timer.start();
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(_timer.tick);
      if (!_timer.isRunning) {
        _ticker?.cancel();
        _ticker = null;
      }
    });
    setState(() {});
  }

  void _pauseTimer() {
    _timer.pause();
    _ticker?.cancel();
    _ticker = null;
    setState(() {});
  }

  void _resumeTimer() {
    _timer.resume();
    _startTimer();
  }

  void _advanceTimer() {
    if (_timer.stepIndex == _flow.recipe.steps.length - 1) {
      final weightText = _weightController.text.trim();
      final weight = int.tryParse(weightText);
      if (weightText.isNotEmpty &&
          (weight == null ||
              weight < BrewFlowState.minBrewWeightGrams ||
              weight > BrewFlowState.maxBrewWeightGrams)) {
        setState(
          () => _weightError =
              'Enter a whole number from ${BrewFlowState.minBrewWeightGrams} '
              'to ${BrewFlowState.maxBrewWeightGrams} g.',
        );
        return;
      }
      _timer.isRunning = false;
      _timer.isPaused = false;
      _timer.remainingSeconds = 0;
      _ticker?.cancel();
      _ticker = null;
      _flow.brewWeightGrams = weight;
      _go(BrewPage.reflection);
      return;
    }
    _timer.isRunning = false;
    _timer.isPaused = false;
    _timer.remainingSeconds = 0;
    _timer.advance();
    _startTimer();
    setState(() {});
  }

  void _saveBrew() {
    _flow.reflection = _reflectionController.text;
    _flow.save(dateLabel: 'Today');
    _go(BrewPage.saved);
  }

  void _back() {
    _go(switch (_flow.page) {
      BrewPage.setup => BrewPage.home,
      BrewPage.recipe => BrewPage.setup,
      BrewPage.timer => BrewPage.recipe,
      BrewPage.reflection => BrewPage.timer,
      BrewPage.saved => BrewPage.journal,
      _ => BrewPage.home,
    });
  }

  bool get _isWorkflow => switch (_flow.page) {
    BrewPage.setup ||
    BrewPage.recipe ||
    BrewPage.timer ||
    BrewPage.reflection ||
    BrewPage.saved => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _isWorkflow
            ? IconButton(
                tooltip: 'Back',
                onPressed: _back,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: Text(
          _isWorkflow ? _workflowTitle : 'slurry',
          style: TextStyle(
            fontFamily: _isWorkflow ? null : 'Georgia',
            fontSize: _isWorkflow ? null : 23,
            fontWeight: FontWeight.w600,
            letterSpacing: _isWorkflow ? 0 : 1.2,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(child: _buildPage()),
      bottomNavigationBar: _isWorkflow
          ? null
          : NavigationBar(
              selectedIndex: _navigationIndex,
              onDestinationSelected: (index) {
                _go(
                  switch (index) {
                    0 => BrewPage.home,
                    1 => BrewPage.beans,
                    2 => BrewPage.journal,
                    _ => BrewPage.settings,
                  },
                );
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.coffee_outlined),
                  selectedIcon: Icon(Icons.coffee),
                  label: 'Beans',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'Journal',
                ),
                NavigationDestination(
                  icon: Icon(Icons.tune),
                  label: 'Settings',
                ),
              ],
            ),
    );
  }

  int get _navigationIndex => switch (_flow.page) {
    BrewPage.beans => 1,
    BrewPage.journal || BrewPage.saved => 2,
    BrewPage.settings => 3,
    _ => 0,
  };

  String get _workflowTitle => switch (_flow.page) {
    BrewPage.setup => 'Your coffee',
    BrewPage.recipe => 'Your recipe',
    BrewPage.timer => 'Brew along',
    BrewPage.reflection => 'A moment to reflect',
    BrewPage.saved => 'Saved to journal',
    _ => 'slurry',
  };

  Widget _buildPage() => switch (_flow.page) {
    BrewPage.home => _homePage(),
    BrewPage.beans => _beansPage(),
    BrewPage.journal => _journalPage(),
    BrewPage.settings => _settingsPage(),
    BrewPage.setup => _setupPage(),
    BrewPage.recipe => _recipePage(),
    BrewPage.timer => _timerPage(),
    BrewPage.reflection => _reflectionPage(),
    BrewPage.saved => _savedPage(),
  };

  Widget _page(List<Widget> children) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
    children: children,
  );

  Widget _homePage() => _page([
    Text('A slower morning,', style: _displayStyle(context, 31)),
    Text('one cup at a time.', style: _displayStyle(context, 31)),
    const SizedBox(height: 8),
    const Text('A little space for better coffee.'),
    const SizedBox(height: 24),
    _beanCard(),
    const SizedBox(height: 18),
    _primaryButton(
      label: 'Brew with this bean',
      onPressed: _beginFreshBrew,
      icon: Icons.water_drop_outlined,
    ),
    const SizedBox(height: 28),
    _sectionTitle(context, 'Recently brewed', 'Your last few cups'),
    const SizedBox(height: 10),
    ..._flow.journal.take(2).map(_compactJournalCard),
  ]);

  Widget _beansPage() => _page([
    Text('On your shelf', style: _displayStyle(context, 30)),
    const SizedBox(height: 8),
    const Text('Good coffee, ready when you are.'),
    const SizedBox(height: 20),
    _beanCard(),
    const SizedBox(height: 14),
    _outlinedButton(
      label: 'Set up a brew',
      onPressed: _beginFreshBrew,
    ),
    const SizedBox(height: 20),
    _quietCard(
      child: const Row(
        children: [
          Icon(Icons.eco_outlined),
          SizedBox(width: 12),
          Expanded(
            child: Text('Washed lots can be delicate. Start with a gentle pour.'),
          ),
        ],
      ),
    ),
  ]);

  Widget _beanCard() => _quietCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 66,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D9C8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.spa_outlined, size: 27),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(CoffeeBean.haloBeriti.name, style: _cardTitle(context)),
                  const SizedBox(height: 3),
                  Text(CoffeeBean.haloBeriti.origin),
                  Text(
                    '${CoffeeBean.haloBeriti.process} · ${CoffeeBean.haloBeriti.roast}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
        const Divider(height: 25),
        Text(
          CoffeeBean.haloBeriti.notes,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF695E50),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    ),
  );

  Widget _setupPage() => _page([
    Text('Let’s make it yours.', style: _displayStyle(context, 29)),
    const SizedBox(height: 6),
    const Text('A few small choices shape your cup.'),
    const SizedBox(height: 21),
    _quietCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(context, 'BREWER'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final method in BrewMethod.values)
                ChoiceChip(
                  label: Text(_methodName(method)),
                  selected: _flow.method == method,
                  onSelected: (_) =>
                      setState(() => _flow.configure(method: method)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _label(context, 'HOW MANY CUPS?'),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              for (var count = 1; count <= 4; count++)
                ButtonSegment(value: count, label: Text('$count')),
            ],
            selected: {_flow.servings},
            onSelectionChanged: (selection) =>
                setState(() => _flow.configure(servings: selection.first)),
          ),
          const SizedBox(height: 20),
          _label(context, 'TASTE DIRECTION'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final direction in TasteDirection.values)
                ChoiceChip(
                  label: Text(_tasteName(direction)),
                  selected: _flow.taste == direction,
                  onSelected: (_) =>
                      setState(() => _flow.configure(taste: direction)),
                ),
            ],
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    _primaryButton(
      label: 'Create my recipe',
      onPressed: () {
        _flow.configure();
        _go(BrewPage.recipe);
      },
      icon: Icons.auto_awesome_outlined,
    ),
  ]);

  Widget _recipePage() {
    final recipe = _flow.recipe;
    return _page([
      Text(
        '${_flow.method == BrewMethod.switchDripper ? 'A gentle' : 'A bright'} '
        '${_methodName(_flow.method)} for Halo Beriti.',
        style: _displayStyle(context, 28),
      ),
      const SizedBox(height: 8),
      const Text('A starting point, ready for your own little adjustments.'),
      const SizedBox(height: 18),
      _quietCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 18,
              runSpacing: 14,
              children: [
                _metric('Coffee', '${recipe.doseGrams} g'),
                _metric('Water', '${recipe.waterGrams} g'),
                _metric('Ratio', '1:${recipe.ratio.toStringAsFixed(1)}'),
                _metric('Water temp', '${recipe.temperatureCelsius}°C'),
              ],
            ),
            const SizedBox(height: 18),
            Text('Grind · ${recipe.grindGuidance}'),
            const Divider(height: 28),
            for (final step in recipe.steps)
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 7),
                    const SizedBox(width: 10),
                    Expanded(child: Text(step.name)),
                    if (step.waterGrams > 0)
                      Text('+${step.waterGrams} g  ·  '),
                    Text('${step.durationSeconds}s'),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _quietCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Make it yours', style: _cardTitle(context)),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(child: Text('Coffee dose')),
                IconButton(
                  tooltip: 'Decrease coffee dose',
                  onPressed: recipe.doseGrams > RecipeSuggestionInput.minDoseGrams
                      ? () => setState(
                          () => _flow.editRecipe(doseGrams: recipe.doseGrams - 1),
                        )
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${recipe.doseGrams} g'),
                IconButton(
                  tooltip: 'Increase coffee dose',
                  onPressed: recipe.doseGrams < RecipeSuggestionInput.maxDoseGrams
                      ? () => setState(
                          () => _flow.editRecipe(doseGrams: recipe.doseGrams + 1),
                        )
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            Row(
              children: [
                const Expanded(child: Text('Strength')),
                Text('1:${recipe.ratio.toStringAsFixed(1)}'),
              ],
            ),
            Slider(
              min: 15,
              max: 18,
              divisions: 12,
              label: '1:${recipe.ratio.toStringAsFixed(1)}',
              value: recipe.ratio,
              onChanged: (value) => setState(
                () => _flow.editRecipe(ratio: (value * 10).round() / 10),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _primaryButton(
        label: 'Start brewing',
        onPressed: () {
          if (!identical(_timerRecipe, _flow.recipe)) {
            _timer = BrewTimer(_flow.recipe.steps);
            _timerRecipe = _flow.recipe;
          }
          _go(BrewPage.timer);
        },
        icon: Icons.play_arrow,
      ),
    ]);
  }

  Widget _timerPage() {
    final step = _flow.recipe.steps[_timer.stepIndex];
    return _page([
      Text('You’re doing lovely.', style: _displayStyle(context, 29)),
      const SizedBox(height: 5),
      Text('Step ${_timer.stepIndex + 1} of ${_flow.recipe.steps.length}'),
      const SizedBox(height: 22),
      _quietCard(
        child: Column(
          children: [
            Text(
              step.name,
              style: _displayStyle(context, 25),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              step.waterGrams > 0
                  ? 'Pour ${step.waterGrams} g of water'
                  : 'Let the coffee draw down',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 22),
            Semantics(
              label: 'Brew timer',
              value: _formatTime(_timer.remainingSeconds),
              child: Text(
                _formatTime(_timer.remainingSeconds),
                style: _displayStyle(context, 54),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              children: [
                if (!_timer.isRunning && !_timer.isPaused && !_timer.canAdvance)
                  _outlinedButton(label: 'Start timer', onPressed: _startTimer),
                if (_timer.isRunning)
                  _outlinedButton(label: 'Pause', onPressed: _pauseTimer),
                if (_timer.isPaused)
                  _outlinedButton(label: 'Resume', onPressed: _resumeTimer),
                if (_timer.remainingSeconds == 0 &&
                    _timer.stepIndex < _flow.recipe.steps.length - 1)
                  _outlinedButton(
                    label: 'Next step',
                    onPressed: _advanceTimer,
                  ),
                if (_timer.stepIndex == _flow.recipe.steps.length - 1)
                  _outlinedButton(
                    label: 'Finish brew',
                    onPressed: _advanceTimer,
                  ),
                if (_timer.remainingSeconds > 0)
                  TextButton(
                    onPressed: _advanceTimer,
                    child: const Text('Skip step'),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      _quietCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('On the scale', style: _cardTitle(context)),
            const SizedBox(height: 4),
            const Text('Optional · enter your finished cup weight'),
            const SizedBox(height: 10),
            TextField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: false),
              onChanged: (_) {
                if (_weightError != null) {
                  setState(() => _weightError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Brew weight',
                suffixText: 'g',
                errorText: _weightError,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _flow.method == BrewMethod.switchDripper
            ? 'Keep the Switch closed during the steep, then open to draw down.'
            : 'Pour in slow circles, keeping the bed of coffee level.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ]);
  }

  Widget _reflectionPage() => _page([
    Text('How did it taste?', style: _displayStyle(context, 30)),
    const SizedBox(height: 7),
    const Text('Your notes help make the next cup even better.'),
    const SizedBox(height: 20),
    _quietCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(context, 'YOUR CUP TODAY'),
          const SizedBox(height: 8),
          Text(
            '${_flow.recipe.doseGrams} g coffee · '
            '${_flow.recipe.waterGrams} g water · ${_methodName(_flow.method)}',
            style: _cardTitle(context),
          ),
          if (_flow.brewWeightGrams != null) ...[
            const SizedBox(height: 5),
            Text('Finished cup · ${_flow.brewWeightGrams} g'),
          ],
        ],
      ),
    ),
    const SizedBox(height: 18),
    _label(context, 'GIVE IT A STAR RATING'),
    const SizedBox(height: 8),
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            tooltip: '$star out of 5 stars',
            onPressed: () => setState(() => _flow.rating = star),
            icon: Icon(
              star <= _flow.rating ? Icons.star : Icons.star_border,
              color: const Color(0xFF9A7444),
              size: 34,
            ),
          ),
      ],
    ),
    const SizedBox(height: 10),
    TextField(
      controller: _reflectionController,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: 'What did you notice?',
        hintText: 'A flavor, a feeling, or something to change next time…',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
    ),
    const SizedBox(height: 18),
    _primaryButton(
      label: 'Save this brew',
      onPressed: _flow.rating > 0 && _flow.savedEntry == null
          ? _saveBrew
          : null,
      icon: Icons.bookmark_add_outlined,
    ),
  ]);

  Widget _savedPage() => _page([
    const SizedBox(height: 28),
    const Icon(Icons.check_circle_outline, size: 64, color: Color(0xFF55735B)),
    const SizedBox(height: 18),
    Text('A cup worth remembering.', style: _displayStyle(context, 29)),
    const SizedBox(height: 8),
    const Text('Your Halo Beriti brew is safely tucked into your journal.'),
    const SizedBox(height: 20),
    _compactJournalCard(_flow.journal.first),
    const SizedBox(height: 16),
    _primaryButton(
      label: 'Open your journal',
      onPressed: () => _go(BrewPage.journal),
      icon: Icons.menu_book_outlined,
    ),
    const SizedBox(height: 8),
    _outlinedButton(label: 'Back home', onPressed: () => _go(BrewPage.home)),
  ]);

  Widget _journalPage() => _page([
    Text('Your coffee journal', style: _displayStyle(context, 30)),
    const SizedBox(height: 6),
    const Text('Small notes from all the cups along the way.'),
    const SizedBox(height: 18),
    for (final entry in _flow.journal) _compactJournalCard(entry),
  ]);

  Widget _compactJournalCard(BrewJournalEntry entry) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: _quietCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(entry.beanName, style: _cardTitle(context))),
              Text(
                List.filled(entry.rating, '★').join(),
                style: const TextStyle(color: Color(0xFF9A7444), fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${entry.dateLabel} · ${_methodName(entry.method)} · '
            '${entry.doseGrams} g / ${entry.waterGrams} g',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (entry.brewWeightGrams != null) ...[
            const SizedBox(height: 5),
            Text(
              'Cup weight · ${entry.brewWeightGrams} g',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (entry.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(entry.note, style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    ),
  );

  Widget _settingsPage() => _page([
    Text('A few preferences', style: _displayStyle(context, 30)),
    const SizedBox(height: 8),
    const Text('Just for this little prototype.'),
    const SizedBox(height: 20),
    _quietCard(
      child: const Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.palette_outlined),
            title: Text('Appearance'),
            subtitle: Text('Warm morning light'),
            trailing: Icon(Icons.check),
          ),
          Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.cloud_off_outlined),
            title: Text('Your data stays here'),
            subtitle: Text('This demo saves everything in memory only.'),
          ),
        ],
      ),
    ),
  ]);

  Widget _quietCard({required Widget child}) => Card(
    margin: EdgeInsets.zero,
    color: const Color(0xFFFBF8F2),
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFEAE3D8)),
    ),
    child: Padding(padding: const EdgeInsets.all(18), child: child),
  );

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
    required IconData icon,
  }) => SizedBox(
    height: 54,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF526D55),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _outlinedButton({
    required String label,
    required VoidCallback? onPressed,
  }) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF526D55),
      side: const BorderSide(color: Color(0xFF879986)),
      minimumSize: const Size(0, 46),
    ),
    child: Text(label),
  );

  Widget _sectionTitle(BuildContext context, String title, String subtitle) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _cardTitle(context)),
          const SizedBox(height: 3),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      );

  Widget _metric(String label, String value) => SizedBox(
    width: 106,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 3),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );

  Widget _label(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      letterSpacing: 1.1,
      fontWeight: FontWeight.w700,
      color: const Color(0xFF73695D),
    ),
  );

  TextStyle _displayStyle(BuildContext context, double size) => TextStyle(
    fontFamily: 'Georgia',
    fontSize: size,
    height: 1.15,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.5,
    color: const Color(0xFF332B24),
  );

  TextStyle? _cardTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: const Color(0xFF3A322B),
      );

  String _methodName(BrewMethod method) => switch (method) {
    BrewMethod.v60 => 'V60',
    BrewMethod.origami => 'Origami',
    BrewMethod.switchDripper => 'Switch',
  };

  String _tasteName(TasteDirection direction) => switch (direction) {
    TasteDirection.bright => 'Bright',
    TasteDirection.balanced => 'Balanced',
    TasteDirection.sweet => 'Sweet',
  };

  String _formatTime(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
      '${(seconds % 60).toString().padLeft(2, '0')}';
}
