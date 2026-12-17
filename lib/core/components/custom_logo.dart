import 'package:flutter/material.dart';

/// The Berseri mark: a solid plate with the flower knocked out of it.
///
/// The artwork ships as a transparent PNG whose ink is plain white, so it is
/// always tinted to [ColorScheme.onSurface] instead of relying on the file's
/// own white — otherwise the mark disappears on the cream and dark surfaces
/// the app actually paints.
class BerseriMark extends StatelessWidget {
  const BerseriMark({super.key, this.size = 32, this.color});

  /// Transparent PNG inside `assets/images/`.
  static const String assetPath = 'assets/images/logo.png';

  /// Native aspect ratio of [assetPath] (712 x 695).
  static const double aspect = 712 / 695;

  /// Rendered height; width follows [aspect].
  final double size;

  /// Tint override; defaults to [ColorScheme.onSurface].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: size,
      width: size * aspect,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.high,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      colorBlendMode: BlendMode.srcIn,
    );
  }
}
