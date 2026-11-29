import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A quiet, Apple-like ambient backdrop. It gives the translucent surfaces
/// something to blur without turning the product into a gradient poster.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(
            child: IgnorePointer(
              child: CustomPaint(painter: _AmbientBackdropPainter()),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AmbientBackdropPainter extends CustomPainter {
  const _AmbientBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = AppPalette.background);

    void blob(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [color, color.withValues(alpha: 0)],
          [0, 1],
        );
      canvas.drawCircle(center, radius, paint);
    }

    blob(
      Offset(size.width * 0.08, -size.height * 0.02),
      math.max(size.width, size.height) * 0.58,
      AppPalette.primary.withValues(alpha: 0.12),
    );
    blob(
      Offset(size.width * 1.02, size.height * 0.08),
      math.max(size.width, size.height) * 0.48,
      const Color(0xFFFFC2A8).withValues(alpha: 0.09),
    );
    blob(
      Offset(size.width * -0.02, size.height * 0.88),
      math.max(size.width, size.height) * 0.52,
      const Color(0xFF9BE7D0).withValues(alpha: 0.07),
    );
    blob(
      Offset(size.width * 0.62, size.height * 0.38),
      math.max(size.width, size.height) * 0.56,
      Colors.white.withValues(alpha: 0.38),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Frosted glass surface with a hairline specular edge. Use it sparingly:
/// navigation, notices and bottom sheets. Normal content cards stay opaque.
class AppGlassSurface extends StatelessWidget {
  const AppGlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 28,
    this.blurSigma = 24,
    this.tint,
    this.borderColor,
    this.showHighlight = true,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final double blurSigma;
  final Color? tint;
  final Color? borderColor;
  final bool showHighlight;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final baseTint = tint ?? Colors.white;
    final highlight = showHighlight
        ? Positioned(
            top: 0,
            left: borderRadius * 1.2,
            right: borderRadius * 1.2,
            child: IgnorePointer(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0),
                      Colors.white.withValues(alpha: 0.9),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: const Color(0xFF1C1C1E).withValues(alpha: 0.10),
                  blurRadius: 32,
                  spreadRadius: -10,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: AppPalette.primary.withValues(alpha: 0.05),
                  blurRadius: 22,
                  spreadRadius: -12,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  baseTint.withValues(alpha: 0.78),
                  baseTint.withValues(alpha: 0.52),
                ],
              ),
              borderRadius: radius,
              border: Border.all(
                color:
                    borderColor ??
                    Colors.white.withValues(alpha: 0.64),
                width: 0.8,
              ),
            ),
            child: Stack(
              children: [
                highlight,
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact circular glass action, for things like close, search and share.
class AppGlassIconButton extends StatelessWidget {
  const AppGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 42,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppGlassSurface(
      borderRadius: 999,
      padding: EdgeInsets.zero,
      blurSigma: 18,
      shadow: false,
      child: SizedBox(
        width: size,
        height: size,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: 20,
            color: colorScheme.onSurface.withValues(alpha: 0.86),
          ),
        ),
      ),
    );
  }
}
