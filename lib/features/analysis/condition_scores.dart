/// Samakan dengan confidenceThreshold di SkinConditionService (0.25).
///
/// Model v2 menambahkan class `normal` dan memakai split data baru; threshold
/// 0.25 dipakai untuk menahan box background ber-confidence rendah, berbeda
/// dari model lama yang perlu diturunkan ke 0.05.
const double visibleConditionScore = 0.25;

/// Class `normal` adalah hasil model, bukan kondisi kulit yang ditampilkan
/// atau dijadikan target rekomendasi ingredient.
const Set<String> nonVisibleConditionLabels = {'normal'};

bool isVisibleConditionLabel(String label) =>
    !nonVisibleConditionLabels.contains(label.trim().toLowerCase());

List<String> visibleConditionsOf(Map<String, double> conditionScores) {
  final visible = [
    for (final entry in conditionScores.entries)
      if (entry.value >= visibleConditionScore &&
          isVisibleConditionLabel(entry.key))
        entry,
  ]..sort((a, b) => b.value.compareTo(a.value));

  return [for (final entry in visible) entry.key];
}
