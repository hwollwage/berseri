import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:berseri/features/classification/data/face_detector_service.dart';
import 'package:berseri/features/classification/data/skin_condition_service.dart';
import 'package:berseri/features/classification/data/skin_type_service.dart';
import 'package:berseri/features/classification/domain/classification_result.dart';
import 'package:berseri/features/classification/domain/face_not_detected_exception.dart';

class ClassificationRepository {
  ClassificationRepository(
    this._faceDetector,
    this._skinTypeService,
    this._conditionService,
  );

  final FaceDetectorService _faceDetector;
  final SkinTypeService _skinTypeService;
  final SkinConditionService _conditionService;

  Future<ClassificationResult> classifyImage(File image) async {
    final detection = await _faceDetector.detect(image);
    if (detection == null) {
      throw const FaceNotDetectedException();
    }

    final tmp = await getTemporaryDirectory();
    final croppedFile = File(
      '${tmp.path}/face_crop_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await croppedFile.writeAsBytes(detection.croppedBytes);

    final skinTypeResult = await _skinTypeService.predict(croppedFile);
    final conditionDetections = await _conditionService.predict(croppedFile);

    debugPrint('=== SKIN TYPE DARI MODEL: ${skinTypeResult.topLabel} (${(skinTypeResult.topScore * 100).toStringAsFixed(1)}%) ===');
    debugPrint('=== SKIN TYPE YANG MASUK DRAFT: ${skinTypeResult.topLabel} ===');

    final scores = <String, double>{};
    for (final d in conditionDetections) {
      if (d.label == SkinConditionService.normalLabel) continue;
      final prev = scores[d.label];
      if (prev == null || d.confidence > prev) scores[d.label] = d.confidence;
    }
    final ordered = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ClassificationResult(
      skinType: skinTypeResult.topLabel,
      skinTypeConfidence: skinTypeResult.topScore,
      skinTypeScores: skinTypeResult.scores,
      conditionScores: {for (final e in ordered) e.key: e.value},
      croppedFile: croppedFile,
    );
  }

  Future<void> dispose() async {
    await _faceDetector.dispose();
    await _skinTypeService.dispose();
    await _conditionService.dispose();
  }
}

final classificationRepositoryProvider = Provider<ClassificationRepository>((
  ref,
) {
  final repository = ClassificationRepository(
    FaceDetectorService(),
    SkinTypeService(),
    SkinConditionService(),
  );
  ref.onDispose(repository.dispose);
  return repository;
});
