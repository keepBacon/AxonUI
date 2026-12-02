import 'package:flutter/material.dart';

import '../flclash/glass.dart';
import 'models.dart';

/// Static, code-drawn backgrounds: no images or runtime permissions.
class LauncherBackdrop extends StatelessWidget {
  const LauncherBackdrop({
    super.key,
    required this.background,
    required this.glassLevel,
    required this.child,
  });

  final LauncherBackground background;
  final int glassLevel;
  final Widget child;

  static List<Color> colorsFor(LauncherBackground background) =>
      switch (background) {
        LauncherBackground.mist => [
          const Color(0xFFB3D5F4),
          const Color(0xFFDCD3F2),
        ],
        LauncherBackground.aurora => [
          const Color(0xFF8CCBC1),
          const Color(0xFFB6B4E8),
        ],
        LauncherBackground.dusk => [
          const Color(0xFFE7B7AD),
          const Color(0xFFC8B0E3),
        ],
      };

  @override
  Widget build(BuildContext context) {
    final colors = colorsFor(background);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FlAmbientBackdrop(
      level: glassLevel,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF14151B) : const Color(0xFFF0EEF2),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-.9, -.85),
                radius: 1.15,
                colors: [
                  colors.first.withValues(alpha: dark ? .19 : .48),
                  colors.first.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(1.1, .25),
                radius: 1,
                colors: [
                  colors.last.withValues(alpha: dark ? .14 : .42),
                  colors.last.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
