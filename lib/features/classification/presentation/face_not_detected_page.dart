import 'package:berseri/core/components/app_back_button.dart';
import 'package:berseri/core/components/app_spacing.dart';
import 'package:berseri/core/components/brand.dart';
import 'package:berseri/core/components/custom_button.dart';
import 'package:flutter/material.dart';

/// Shown when ML Kit finds no face in the captured/picked photo, so the skin
/// models are never fed a non-face image.
class FaceNotDetectedPage extends StatelessWidget {
  const FaceNotDetectedPage({super.key, required this.onRetake});

  /// Clears the rejected capture so the camera is ready for a new one.
  final VoidCallback onRetake;

  static const String title = 'Face not detected';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutter,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBackButton(),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.face_retouching_off_outlined,
                          size: 40,
                          color: BrandText.accent(context),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      Text(
                        title,
                        style: BrandText.headline(context, fontSize: 30),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      Text(
                        "We couldn't find a full face in your photo. Move "
                        'closer, make sure your whole face is inside the guide '
                        'frame, and avoid shadows or anything covering it.',
                        style: BrandText.body(context),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      const _Hint(
                        icon: Icons.wb_sunny_outlined,
                        text: 'Face a light source, without backlight.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const _Hint(
                        icon: Icons.face_outlined,
                        text: 'Keep your forehead and chin visible.',
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: CustomButton(
                  text: 'Retake photo',
                  onPressed: () {
                    Navigator.of(context).pop();
                    onRetake();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: BrandText.accent(context)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: BrandText.body(context))),
      ],
    );
  }
}
