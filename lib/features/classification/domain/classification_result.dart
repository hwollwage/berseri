import 'dart:io';

class ClassificationResult {
  const ClassificationResult({
    required this.skinType,
    required this.skinTypeConfidence,
    this.skinTypeScores = const <String, double>{},
    required this.conditionScores,
    this.croppedFile,
  });

  final String skinType;
  final double skinTypeConfidence;

  /// Full skin type model distribution keyed by [SkinType.value].
  final Map<String, double> skinTypeScores;

  final Map<String, double> conditionScores;
  final File? croppedFile;
}
