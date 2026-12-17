import 'package:berseri/features/questionnaire/models/skin_type.dart';

/// Weight of the on-device skin type model when both signals are available.
///
/// The image model is the primary signal; the questionnaire contributes as a
/// complementary self-report signal.
const double skinTypeModelWeight = 0.6;

/// Weight of the questionnaire distribution when both signals are available.
const double skinTypeQuestionnaireWeight = 0.4;

/// Fuses the ML model score distribution and the questionnaire distribution.
///
/// Either side may be empty: if the photo classification failed, the
/// questionnaire decides; if no answers are available, the model decides.
SkinTypeEstimate fuseSkinType({
  required Map<String, double> modelScores,
  required Map<SkinType, double> questionnaireScores,
}) {
  final model = _normalizeModelScores(modelScores);
  final questionnaire = _normalizeQuestionnaireScores(questionnaireScores);

  if (model.isEmpty && questionnaire.isEmpty) {
    return const SkinTypeEstimate(skinType: SkinType.normal, confidence: 0);
  }
  if (model.isEmpty) return bestSkinType(questionnaire);
  if (questionnaire.isEmpty) return bestSkinType(model);

  final combined = <SkinType, double>{
    for (final type in SkinType.values)
      type:
          skinTypeModelWeight * (model[type] ?? 0) +
          skinTypeQuestionnaireWeight * (questionnaire[type] ?? 0),
  };
  return bestSkinType(combined);
}

Map<SkinType, double> _normalizeModelScores(Map<String, double> raw) {
  final values = <SkinType, double>{};
  var total = 0.0;

  for (final type in SkinType.values) {
    final score = raw[type.value];
    if (score == null || !score.isFinite || score <= 0) continue;
    values[type] = score;
    total += score;
  }

  if (total <= 0) return const <SkinType, double>{};
  return {for (final entry in values.entries) entry.key: entry.value / total};
}

Map<SkinType, double> _normalizeQuestionnaireScores(Map<SkinType, double> raw) {
  final values = <SkinType, double>{};
  var total = 0.0;

  for (final type in SkinType.values) {
    final score = raw[type];
    if (score == null || !score.isFinite || score <= 0) continue;
    values[type] = score;
    total += score;
  }

  if (total <= 0) return const <SkinType, double>{};
  return {for (final entry in values.entries) entry.key: entry.value / total};
}
