import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../home/home_page.dart';

/// Animated startup screen that showcases the app's custom meter-and-tiers
/// logo with luminous energy ripples, rotating gradient halo, shimmering
/// typography, and ambient aura before transitioning smoothly into [HomePage].
class StartupScreen extends StatefulWidget {
  const StartupScreen({
    this.duration = const Duration(milliseconds: 4000),
    this.homeBuilder,
    super.key,
  });

  /// Total duration of the intro animation before navigating to [HomePage].
  final Duration duration;

  /// Optional builder for the destination page (defaults to [HomePage]).
  final WidgetBuilder? homeBuilder;

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _shimmerController;
  bool _navigated = false;

  static const String _logoAsset = 'assets/icon/app_icon.png';

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _goToHome();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _introController.value = 1.0;
        _goToHome();
      } else {
        _introController.forward();
        _shimmerController.repeat();
      }
    });
  }

  @override
  void dispose() {
    _introController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _goToHome() {
    if (_navigated || !mounted) return;
    _navigated = true;

    final destination = widget.homeBuilder?.call(context) ?? const HomePage();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF06111C) : const Color(0xFFF3F8FF);
    final textColor =
        isDark ? const Color(0xFFF0F4FF) : const Color(0xFF0B1C2E);
    final subColor = isDark ? const Color(0xFFA6B8CE) : const Color(0xFF475C77);

    return Scaffold(
      backgroundColor: bgColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goToHome,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final shortest = math.min(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            final isCompactHeight = constraints.maxHeight < 460;
            final emblemSize = (shortest * (isCompactHeight ? 0.34 : 0.38))
                .clamp(112.0, 204.0);
            final isTablet = constraints.maxWidth >= 600;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Ambient breathing radial glow behind the logo.
                AnimatedBuilder(
                  animation: _introController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _AmbientAuraPainter(
                        progress: _introController.value,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
                SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _AnimatedLogoEmblem(
                              size: emblemSize,
                              intro: _introController,
                              shimmer: _shimmerController,
                              isDark: isDark,
                              assetPath: _logoAsset,
                            ),
                            SizedBox(height: isCompactHeight ? 14 : 26),
                            _AnimatedTitleBlock(
                              intro: _introController,
                              shimmer: _shimmerController,
                              textColor: textColor,
                              subColor: subColor,
                              isTablet: isTablet,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AnimatedLogoEmblem extends StatelessWidget {
  const _AnimatedLogoEmblem({
    required this.size,
    required this.intro,
    required this.shimmer,
    required this.isDark,
    required this.assetPath,
  });

  final double size;
  final Animation<double> intro;
  final Animation<double> shimmer;
  final bool isDark;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.68;

    return AnimatedBuilder(
      animation: Listenable.merge([intro, shimmer]),
      builder: (context, child) {
        final p = intro.value;
        final pop = Curves.easeOutBack.transform((p / 0.50).clamp(0.0, 1.0));
        final fade = (p / 0.25).clamp(0.0, 1.0);
        final settleTilt =
            (1 - Curves.easeOutCubic.transform((p / 0.55).clamp(0.0, 1.0))) *
                (-0.14);
        final pulse = 1.0 + 0.025 * math.sin(p * math.pi * 2);

        return SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _EnergyHaloPainter(
                  progress: p,
                  isDark: isDark,
                ),
              ),
              Opacity(
                opacity: fade,
                child: Transform.rotate(
                  angle: settleTilt,
                  child: Transform.scale(
                    scale: (pop * pulse).clamp(0.0, 1.15),
                    child: Container(
                      width: badgeSize,
                      height: badgeSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00C8FF).withValues(
                              alpha: (isDark ? 0.36 : 0.26) * fade,
                            ),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: const Color(0xFFFFB300).withValues(
                              alpha: (isDark ? 0.16 : 0.12) * fade,
                            ),
                            blurRadius: 18,
                            offset: const Offset(4, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipOval(
                            child: Transform.scale(
                              scale: 1.18,
                              child: child,
                            ),
                          ),
                          // Diagonal glass sheen sweep across the logo.
                          IgnorePointer(
                            child: ClipOval(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment(
                                      (shimmer.value * 3.0) - 2.0,
                                      -1.0,
                                    ),
                                    end: Alignment(
                                      (shimmer.value * 3.0) - 0.8,
                                      1.0,
                                    ),
                                    colors: [
                                      Colors.transparent,
                                      Colors.white.withValues(alpha: 0.16),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Subtle luminous border ring.
                          IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: isDark ? 0.28 : 0.48,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        cacheWidth: 384,
        cacheHeight: 384,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFF091929),
          child: Icon(
            Icons.bolt_rounded,
            size: 56,
            color: Color(0xFF00E5FF),
          ),
        ),
      ),
    );
  }
}

class _AnimatedTitleBlock extends StatelessWidget {
  const _AnimatedTitleBlock({
    required this.intro,
    required this.shimmer,
    required this.textColor,
    required this.subColor,
    required this.isTablet,
  });

  final Animation<double> intro;
  final Animation<double> shimmer;
  final Color textColor;
  final Color subColor;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final titleFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.32, 0.68, curve: Curves.easeOutCubic),
    );
    final subtitleFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.46, 0.80, curve: Curves.easeOutCubic),
    );

    final titleStyle = (isTablet
            ? Theme.of(context).textTheme.headlineMedium
            : Theme.of(context).textTheme.headlineSmall)
        ?.copyWith(
      fontWeight: FontWeight.w800,
      color: Colors.white,
      letterSpacing: -0.2,
    );

    final subtitleStyle = (isTablet
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.bodyMedium)
        ?.copyWith(
      color: subColor,
      fontWeight: FontWeight.w500,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([titleFade, shimmer]),
          builder: (context, child) {
            final t = titleFade.value;
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 18),
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) {
                    final slide = (shimmer.value * 2.4) - 0.7;
                    return LinearGradient(
                      begin: Alignment(slide - 0.7, -0.2),
                      end: Alignment(slide + 0.7, 0.2),
                      colors: [
                        textColor,
                        const Color(0xFF00E5FF),
                        const Color(0xFFFFB300),
                        textColor,
                      ],
                      stops: const [0.0, 0.38, 0.62, 1.0],
                    ).createShader(bounds);
                  },
                  child: child,
                ),
              ),
            );
          },
          child: Text(
            S.appName,
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: subtitleFade,
          builder: (context, child) {
            final t = subtitleFade.value;
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 12),
                child: child,
              ),
            );
          },
          child: Text(
            S.appTagline,
            textAlign: TextAlign.center,
            style: subtitleStyle,
          ),
        ),
      ],
    );
  }
}

/// Paints soft atmospheric color blooms behind the startup logo.
class _AmbientAuraPainter extends CustomPainter {
  const _AmbientAuraPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius =
        size.shortestSide * (0.48 + 0.14 * math.sin(progress * math.pi));
    final intensity = Curves.easeOut.transform(progress.clamp(0.0, 0.6) / 0.6);

    final primaryGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF00B0FF)
              .withValues(alpha: (isDark ? 0.24 : 0.16) * intensity),
          const Color(0xFF00E676)
              .withValues(alpha: (isDark ? 0.10 : 0.08) * intensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, primaryGlow);

    final accentOffset = Offset(
      center.dx + math.cos(progress * math.pi * 1.5) * size.shortestSide * 0.12,
      center.dy + math.sin(progress * math.pi * 1.5) * size.shortestSide * 0.10,
    );
    final accentGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFB300)
              .withValues(alpha: (isDark ? 0.14 : 0.09) * intensity),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: accentOffset, radius: radius * 0.72),
      );
    canvas.drawCircle(accentOffset, radius * 0.72, accentGlow);
  }

  @override
  bool shouldRepaint(_AmbientAuraPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}

/// Paints expanding energy ripple rings, a rotating gradient halo arc,
/// and orbiting micro-sparks around the app logo.
class _EnergyHaloPainter extends CustomPainter {
  const _EnergyHaloPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide * 0.5;

    // 1. Expanding energy ripple rings.
    for (var i = 0; i < 2; i++) {
      final start = i * 0.16;
      final local = ((progress - start) / 0.75).clamp(0.0, 1.0);
      if (local > 0 && local < 1) {
        final ringRadius =
            r * (0.58 + 0.42 * Curves.easeOutCubic.transform(local));
        final ringAlpha = (1 - local) * (isDark ? 0.42 : 0.32);
        final ringPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 * (1 - local * 0.5)
          ..color = (i == 0 ? const Color(0xFF00E5FF) : const Color(0xFF00E676))
              .withValues(alpha: ringAlpha);
        canvas.drawCircle(center, ringRadius, ringPaint);
      }
    }

    // 2. Rotating luminous gradient arc framing the logo.
    final arcOpacity = math.sin(progress.clamp(0.0, 1.0) * math.pi);
    if (arcOpacity > 0.01) {
      final arcRadius = r * 0.76;
      final arcRect = Rect.fromCircle(center: center, radius: arcRadius);
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          transform: GradientRotation(progress * math.pi * 2.2),
          colors: [
            Colors.transparent,
            const Color(0xFF00E676).withValues(alpha: 0.85 * arcOpacity),
            const Color(0xFF00C8FF).withValues(alpha: 0.95 * arcOpacity),
            const Color(0xFFFFB300).withValues(alpha: 0.90 * arcOpacity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.22, 0.5, 0.78, 1.0],
        ).createShader(arcRect);
      canvas.drawArc(
        arcRect,
        progress * math.pi * 2,
        math.pi * 1.25,
        false,
        arcPaint,
      );
    }

    // 3. Orbiting micro-sparks around the logo.
    final orbitFade = math.sin(
      ((progress - 0.12) / 0.78).clamp(0.0, 1.0) * math.pi,
    );
    if (orbitFade > 0.01) {
      const colors = [
        Color(0xFF00E676),
        Color(0xFF00E5FF),
        Color(0xFFFFB300),
        Color(0xFF00C8FF),
      ];
      for (var i = 0; i < 4; i++) {
        final angle = progress * math.pi * 1.5 + (i * math.pi / 2) + 0.4;
        final dist = r * (0.83 + 0.06 * math.sin(progress * math.pi * 2 + i));
        final pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
        final dotRadius = (i.isEven ? 3.2 : 2.3) * orbitFade;
        final dotPaint = Paint()
          ..color = colors[i].withValues(alpha: 0.9 * orbitFade);
        canvas.drawCircle(pos, dotRadius, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EnergyHaloPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
