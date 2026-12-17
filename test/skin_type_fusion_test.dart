import 'package:berseri/features/analysis/skin_type_fusion.dart';
import 'package:berseri/features/questionnaire/data/questionnaire_data.dart';
import 'package:berseri/features/questionnaire/models/skin_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dryAnswers = {
    'after_washing': 'tight_dry',
    'through_the_day': 'dry_flaky',
    'oily_frequency': 'rarely',
    'end_of_day': 'dry_tight',
    'after_moisturizer': 'still_tight',
  };

  group('questionnaireSkinTypeDistribution', () {
    test('normalizes option votes into shares', () {
      final dist = questionnaireSkinTypeDistribution(dryAnswers);

      expect(dist[SkinType.dry], closeTo(0.8, 1e-9));
      expect(dist[SkinType.normal], closeTo(0.2, 1e-9));
    });

    test('returns empty for unanswered questions', () {
      expect(questionnaireSkinTypeDistribution(const {}), isEmpty);
    });
  });

  group('fuseSkinType', () {
    test('combines model and questionnaire using 60/40 weights', () {
      final fused = fuseSkinType(
        modelScores: {
          'combination': 0.1,
          'dry': 0.7,
          'normal': 0.15,
          'oily': 0.05,
        },
        questionnaireScores: questionnaireSkinTypeDistribution(dryAnswers),
      );

      expect(fused.skinType, SkinType.dry);
      expect(fused.confidence, closeTo(0.74, 1e-9));
    });

    test('model outweighs a disagreeing questionnaire', () {
      final fused = fuseSkinType(
        modelScores: const {'oily': 1.0},
        questionnaireScores: const {SkinType.dry: 1.0},
      );

      expect(fused.skinType, SkinType.oily);
      expect(fused.confidence, closeTo(0.6, 1e-9));
    });

    test('falls back to questionnaire when model failed', () {
      final fused = fuseSkinType(
        modelScores: const {},
        questionnaireScores: questionnaireSkinTypeDistribution(dryAnswers),
      );

      expect(fused.skinType, SkinType.dry);
      expect(fused.confidence, closeTo(0.8, 1e-9));
    });

    test('falls back to model when questionnaire is empty', () {
      final fused = fuseSkinType(
        modelScores: const {'normal': 0.6, 'dry': 0.4},
        questionnaireScores: const {},
      );

      expect(fused.skinType, SkinType.normal);
      expect(fused.confidence, closeTo(0.6, 1e-9));
    });

    test('ignores non-finite and non-positive scores', () {
      final fused = fuseSkinType(
        modelScores: const {'dry': double.nan, 'oily': 0, 'normal': 1},
        questionnaireScores: const {SkinType.dry: 1},
      );

      expect(fused.skinType, SkinType.normal);
      expect(fused.confidence, closeTo(0.6, 1e-9));
    });

    test('top tie falls back to combination skin', () {
      final fused = fuseSkinType(
        modelScores: const {},
        questionnaireScores: const {SkinType.dry: 0.5, SkinType.oily: 0.5},
      );

      expect(fused.skinType, SkinType.combination);
      expect(fused.confidence, closeTo(0.5, 1e-9));
    });

    test('empty inputs fall back to normal with zero confidence', () {
      final fused = fuseSkinType(
        modelScores: const {},
        questionnaireScores: const {},
      );

      expect(fused.skinType, SkinType.normal);
      expect(fused.confidence, 0.0);
    });
  });
}
