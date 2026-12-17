enum SkinType {
  normal('normal'),
  dry('dry'),
  oily('oily'),
  combination('combination');

  const SkinType(this.value);

  final String value;

  String get label => value[0].toUpperCase() + value.substring(1);
}

class SkinTypeEstimate {
  const SkinTypeEstimate({required this.skinType, required this.confidence});

  final SkinType skinType;

  final double confidence;

  String get label => skinType.label;
}

/// Picks the highest-scoring skin type from a normalized score distribution.
///
/// Keeps the existing product rule: an exact top tie falls back to
/// combination skin.
SkinTypeEstimate bestSkinType(Map<SkinType, double> scores) {
  if (scores.isEmpty) {
    return const SkinTypeEstimate(skinType: SkinType.normal, confidence: 0);
  }

  var best = SkinType.normal;
  var bestScore = -1.0;
  var tied = false;

  for (final type in SkinType.values) {
    final score = scores[type] ?? 0;
    if (score > bestScore + 1e-9) {
      best = type;
      bestScore = score;
      tied = false;
    } else if ((score - bestScore).abs() <= 1e-9) {
      tied = true;
    }
  }

  if (bestScore < 0) {
    return const SkinTypeEstimate(skinType: SkinType.normal, confidence: 0);
  }

  return SkinTypeEstimate(
    skinType: tied ? SkinType.combination : best,
    confidence: bestScore,
  );
}
