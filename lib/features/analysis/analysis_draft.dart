import 'package:image_picker/image_picker.dart';

import 'package:berseri/features/questionnaire/models/skin_type.dart';

class AnalysisDraft {
  const AnalysisDraft({
    this.photo,
    this.conditionScores = const <String, double>{},
    this.answers = const <String, String>{},
    this.modelSkinTypeScores = const <String, double>{},
    this.skinType,
    this.skinTypeConfidence,
  });

  final XFile? photo;
  final Map<String, double> conditionScores;
  final Map<String, String> answers;

  /// Full skin type model output kept until questionnaire answers are fused.
  final Map<String, double> modelSkinTypeScores;

  final SkinType? skinType;
  final double? skinTypeConfidence;

  AnalysisDraft withAnswers({
    required Map<String, String> answers,
    required SkinType skinType,
    required double skinTypeConfidence,
  }) {
    return AnalysisDraft(
      photo: photo,
      conditionScores: conditionScores,
      answers: answers,
      modelSkinTypeScores: modelSkinTypeScores,
      skinType: skinType,
      skinTypeConfidence: skinTypeConfidence,
    );
  }
}
