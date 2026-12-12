import 'package:flutter/material.dart';

/// Material 3 adaptive window size classes for phones, tablets, and desktops.
enum ScreenSizeClass {
  /// Narrow & standard phones (`width < 600`).
  compact,

  /// Small tablets, foldables, and landscape phones (`600 <= width < 840`).
  medium,

  /// Large tablets and desktop windows (`width >= 840`).
  expanded,
}

/// Breakpoint and spacing helpers so every page adapts cleanly across
/// small phones, large phones, tablets (portrait & landscape), and desktop.
abstract final class Responsive {
  static const double compactMax = 600;
  static const double mediumMax = 840;
  static const double tinyPhoneMax = 360;
  static const double shortHeightMax = 500;

  static ScreenSizeClass sizeClassOf(BuildContext context) =>
      sizeClassForWidth(MediaQuery.sizeOf(context).width);

  static ScreenSizeClass sizeClassForWidth(double width) {
    if (width < compactMax) return ScreenSizeClass.compact;
    if (width < mediumMax) return ScreenSizeClass.medium;
    return ScreenSizeClass.expanded;
  }

  static bool isCompact(BuildContext context) =>
      sizeClassOf(context) == ScreenSizeClass.compact;

  static bool isExpanded(BuildContext context) =>
      sizeClassOf(context) == ScreenSizeClass.expanded;

  static bool isShortLandscape(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.height < shortHeightMax && size.width > size.height;
  }

  /// Outer page padding tuned per screen width.
  static EdgeInsets pagePadding(double width) {
    if (width < tinyPhoneMax) return const EdgeInsets.all(12);
    if (width < compactMax) return const EdgeInsets.all(16);
    if (width < mediumMax) return const EdgeInsets.all(24);
    return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
  }

  /// Max content width for single-column (compact/medium) and two-pane
  /// (expanded) views.
  static double maxContentWidth(double width) {
    if (width >= mediumMax) return 1160;
    if (width >= compactMax) return 720;
    return 640;
  }
}

/// Centers content within a responsive max width and safe horizontal area.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    required this.child,
    this.maxWidth,
    super.key,
  });

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveMax =
            maxWidth ?? Responsive.maxContentWidth(constraints.maxWidth);
        return SafeArea(
          top: false,
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: effectiveMax),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
