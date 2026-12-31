import 'package:flutter/material.dart';

/// Breakpoint and layout helpers for responsive Android screen sizes
/// (compact phones, standard phones, foldables, and tablets).
class Responsive {
  Responsive._();

  static const double compactWidth = 360;
  static const double tabletWidth = 600;
  static const double maxContentWidth = 840;

  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isCompact(BuildContext context) =>
      widthOf(context) < compactWidth;

  static bool isTablet(BuildContext context) =>
      widthOf(context) >= tabletWidth;

  static EdgeInsets horizontalPadding(BuildContext context) {
    final double width = widthOf(context);
    if (width >= tabletWidth) {
      return const EdgeInsets.symmetric(horizontal: 28);
    }
    if (width < compactWidth) {
      return const EdgeInsets.symmetric(horizontal: 12);
    }
    return const EdgeInsets.symmetric(horizontal: 16);
  }

  static int gridColumns(BuildContext context, {int compact = 2}) {
    final double width = widthOf(context);
    if (width >= 900) {
      return 4;
    }
    if (width >= tabletWidth) {
      return 3;
    }
    return compact;
  }

  static double textScaleClamped(BuildContext context) {
    return MediaQuery.textScalerOf(context).scale(1.0).clamp(0.9, 1.3);
  }
}

/// Centers content and caps maximum width on wide Android screens/tablets.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = Responsive.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
