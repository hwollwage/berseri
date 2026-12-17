# BERSERI

> Machine Learning-Based Skin Analysis and Skincare Ingredient Recommendation

BERSERI is a mobile skincare analysis application that helps users understand their skin type and visible skin conditions through facial image analysis and a short questionnaire.

The application uses Machine Learning for image-based skin analysis and a rule-based recommendation system to provide general skincare ingredient recommendations based on the user's analysis results.

## Overview

Choosing suitable skincare ingredients can be difficult because users may not fully understand their skin type or visible skin conditions. BERSERI aims to provide a simple way for users to perform basic skin analysis through a mobile device.

BERSERI combines these:

- Facial image analysis
- Skin type classification
- Visible skin condition classification
- User questionnaire
- Rule-based ingredient recommendations

## Main Features

### Skin Analysis

Users can capture or upload a facial image and perform an analysis.

The analysis consists of:

- Skin type classification
- Visible skin condition detection
- Skincare questionnaire
- Final skin type determination

### Skin Type Classification

BERSERI classifies skin into four categories:

- Normal
- Dry
- Oily
- Combination

The on-device `assets/models/skin_type.onnx` model outputs a softmax distribution over the four classes. The image-based distribution is fused with the questionnaire distribution (`60%` model + `40%` questionnaire) to determine the final skin type. If one signal is unavailable, the other is used directly.

### Skin Condition Classification

Visible skin conditions are detected with the latest YOLOv8n-seg model:

- Asset: `assets/models/skin_condition_v2.onnx`
- Input: `640 x 640`
- Output classes (in ONNX class order): `acne`, `normal`, `pigmentation`, `redness`, `wrinkles`
- Confidence threshold: `0.25`
- NMS IoU threshold: `0.45`
- `normal` is treated as a non-visible/background class and is not shown or used for ingredient matching.

### Skincare Ingredient Recommendation

Based on the final skin type and detected visible conditions, BERSERI provides general skincare ingredient recommendations from Supabase (`ingredient_suitability`).

The recommendation system is **rule-based**, not generated directly by the Machine Learning model. The result page displays up to **5** recommended ingredients.

### Analysis History

Users can view previous analysis results, including:

- Analysis date
- Skin type
- Detected skin conditions
- Recommended ingredients

### Ingredient Library

Users can explore information about skincare ingredients, including:

- Ingredient name
- General skincare purpose
- Suitable skin types or conditions
- Usage considerations

## Analysis Flow

1. The user opens **Analyze**, reads the photo tips, then captures a photo or picks one from the gallery.
2. ML Kit face detection runs first. If no face is found, a **Face not detected** page is shown and no model is run. Otherwise the face is cropped to a temporary `face_crop_*.jpg` file.
3. The cropped face is sent to:
   - `skin_type.onnx` for the 4-class skin type distribution.
   - `skin_condition_v2.onnx` (YOLOv8n-seg) for visible condition detections, filtered by the confidence/NMS thresholds and excluding `normal`.
4. The user answers the 5-question skincare questionnaire.
5. Questionnaire votes are converted into a skin type distribution and fused with the model distribution (`60%` model, `40%` questionnaire). Classification errors other than "face not detected" are shown with a retry option instead of being silently ignored.
6. During the loading screen, the photo is uploaded to Supabase Storage (`analysis-photos`), the analysis row is saved, and recommended ingredient IDs are computed. The temporary `face_crop_*.jpg` file is deleted after the analysis is saved.
7. The result page shows skin type, visible conditions, and up to 5 recommended ingredients. Past analyses are available in History.

## Build, Run, and Test

```bash
# List connected devices
flutter devices

# Run on a connected device/emulator
flutter run -d <device-id>

# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Static analysis
flutter analyze

# Unit/widget tests
flutter test
```

## Continuous Integration

GitHub Actions runs static analysis and tests on every push and pull request via `.github/workflows/ci.yml`:

- `flutter analyze --no-fatal-infos` — warnings and errors fail the build; existing info-level lints are reported but non-blocking.
- `flutter test --coverage` — runs all unit and widget tests and uploads `coverage/lcov.info` as the `coverage-lcov` artifact.
