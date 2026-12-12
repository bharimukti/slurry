import 'package:flutter_test/flutter_test.dart';
import 'package:slurry/features/brew/domain/brew_flow.dart';

void main() {
  group('BrewFlowState', () {
    test('seeds Halo Beriti and reflects setup and recipe edits', () {
      final flow = BrewFlowState();

      expect(CoffeeBean.haloBeriti.name, 'Halo Beriti');
      expect(CoffeeBean.haloBeriti.process, 'Washed');
      expect(flow.journal, hasLength(2));

      flow.configure(
        method: BrewMethod.origami,
        taste: TasteDirection.sweet,
        servings: 2,
      );
      expect(flow.method, BrewMethod.origami);
      expect(flow.recipe.doseGrams, 30);
      expect(flow.recipe.waterGrams, 510);
      expect(flow.recipe.ratio, 17);
      expect(
        flow.recipe.steps.fold<int>(0, (total, step) => total + step.waterGrams),
        flow.recipe.waterGrams,
      );

      flow.editRecipe(doseGrams: 32, ratio: 16.8);
      expect(flow.recipe.doseGrams, 32);
      expect(flow.recipe.waterGrams, 538);
      expect(flow.recipe.ratio, 16.8);
    });

    test('saves reflection and cup weight to the front of the journal', () {
      final flow = BrewFlowState();
      flow.configure(method: BrewMethod.switchDripper, servings: 1);
      flow.rating = 5;
      flow.reflection = 'Peach and jasmine, lovely finish.';
      flow.brewWeightGrams = 218;

      final saved = flow.save(dateLabel: 'Today');

      expect(flow.journal, hasLength(3));
      expect(flow.journal.first, same(saved));
      expect(saved.beanName, 'Halo Beriti');
      expect(saved.method, BrewMethod.switchDripper);
      expect(saved.rating, 5);
      expect(saved.note, 'Peach and jasmine, lovely finish.');
      expect(saved.brewWeightGrams, 218);
      expect(flow.save(dateLabel: 'Today'), same(saved));
      expect(flow.journal, hasLength(3));
    });

    test('resets all feedback and selections when beginning a fresh brew', () {
      final flow = BrewFlowState();
      flow.configure(
        method: BrewMethod.origami,
        taste: TasteDirection.sweet,
        servings: 2,
      );
      flow.rating = 5;
      flow.reflection = 'Peach and jasmine.';
      flow.brewWeightGrams = 218;
      flow.save(dateLabel: 'Today');

      flow.resetForNewBrew();

      expect(flow.method, BrewMethod.v60);
      expect(flow.taste, TasteDirection.balanced);
      expect(flow.servings, 1);
      expect(flow.rating, 0);
      expect(flow.reflection, isEmpty);
      expect(flow.brewWeightGrams, isNull);
      expect(flow.savedEntry, isNull);
      expect(flow.journal, hasLength(3));
      expect(flow.journal.first.note, 'Peach and jasmine.');
    });

    test('rejects invalid serving count and saving without a rating', () {
      final flow = BrewFlowState();

      expect(() => flow.configure(servings: 0), throwsArgumentError);
      expect(() => flow.configure(servings: 5), throwsArgumentError);
      expect(() => flow.save(dateLabel: 'Today'), throwsStateError);

      flow.rating = 4;
      flow.brewWeightGrams = 0;
      expect(() => flow.save(dateLabel: 'Today'), throwsArgumentError);
      flow.brewWeightGrams = BrewFlowState.maxBrewWeightGrams + 1;
      expect(() => flow.save(dateLabel: 'Today'), throwsArgumentError);
    });
  });

  group('BrewTimer', () {
    test('pauses without losing progress, resumes, and advances through steps', () {
      final timer = BrewTimer(BrewFlowState().recipe.steps);

      timer.start();
      timer.tick();
      expect(timer.remainingSeconds, 44);

      timer.pause();
      timer.tick();
      expect(timer.remainingSeconds, 44);
      expect(timer.isRunning, isFalse);

      timer.resume();
      timer.tick();
      expect(timer.remainingSeconds, 43);
      expect(timer.isRunning, isTrue);

      for (var index = timer.remainingSeconds; index > 0; index--) {
        timer.tick();
      }
      expect(timer.canAdvance, isTrue);
      timer.advance();
      expect(timer.stepIndex, 1);
      expect(timer.remainingSeconds, 30);
    });

    test('does not count down before starting or below zero', () {
      final timer = BrewTimer(BrewFlowState().recipe.steps);

      timer.tick();
      expect(timer.remainingSeconds, 45);
      timer.start();
      for (var index = 0; index < 45; index++) {
        timer.tick();
      }
      timer.tick();
      expect(timer.remainingSeconds, 0);
      expect(timer.isRunning, isFalse);
      expect(timer.canAdvance, isTrue);
    });

    test('completes after the last timed step and cannot advance again', () {
      final timer = BrewTimer(BrewFlowState().recipe.steps);

      for (var step = 0; step < 4; step++) {
        timer.start();
        final duration = timer.remainingSeconds;
        for (var second = 0; second < duration; second++) {
          timer.tick();
        }
        if (step < 3) {
          expect(timer.canAdvance, isTrue);
          timer.advance();
        }
      }

      expect(timer.isComplete, isTrue);
      expect(timer.canAdvance, isFalse);
      expect(timer.remainingSeconds, 0);
      timer.advance();
      expect(timer.stepIndex, 3);
    });
  });
}
