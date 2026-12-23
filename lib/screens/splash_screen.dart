import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../core/app_colors.dart';
import '../core/responsive.dart';
import 'home_screen.dart';

/// End-level VIP splash:
/// film strip aati hai -> scissors cut karta hua guzarta hai ->
/// strip 3 parts mein toot ti hai -> logo pop -> naam + tagline.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _stripIn;
  late final Animation<double> _scissorsMove;
  late final Animation<double> _split;
  late final Animation<double> _logoPop;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _stripIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOutBack),
    );
    _scissorsMove = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.55, curve: Curves.easeInOut),
    );
    _split = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 0.78, curve: Curves.easeOut),
    );
    _logoPop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.62, 0.9, curve: Curves.elasticOut),
    );

    _controller.forward().whenComplete(() {
      if (!mounted) return;
      Get.off(
        () => const HomeScreen(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 600),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stripWidth = (context.screenWidth * 0.78).clamp(240.0, 360.0);
    final pieceWidth = (stripWidth - 16) / 3;
    final pieceHeight = pieceWidth * 0.72;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: Stack(
          children: [
            // Background glow circles
            Positioned(
              top: -context.wp(25),
              right: -context.wp(20),
              child: _GlowCircle(
                size: context.wp(70),
                color: AppColors.purple,
              ),
            ),
            Positioned(
              bottom: -context.wp(30),
              left: -context.wp(25),
              child: _GlowCircle(
                size: context.wp(75),
                color: AppColors.cyan,
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: context.pagePadding,
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: context.contentMaxWidth),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final scissorsOpacity = _controller.value < 0.2
                            ? 0.0
                            : (1 - _split.value).clamp(0.0, 1.0);

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ---- Film strip + scissors ----
                            Opacity(
                              opacity: _stripIn.value.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.8 + (0.2 * _stripIn.value),
                                child: SizedBox(
                                  width: stripWidth,
                                  height: pieceHeight + context.sp(46),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        child: Row(
                                          children: [
                                            for (var i = 0; i < 3; i++) ...[
                                              if (i > 0)
                                                const SizedBox(width: 8),
                                              Transform.translate(
                                                offset: Offset(
                                                  [-18.0, 0.0, 18.0][i] *
                                                      _split.value,
                                                  [12.0, -6.0, 12.0][i] *
                                                      _split.value,
                                                ),
                                                child: Transform.rotate(
                                                  angle: [-0.08, 0.0, 0.08][i] *
                                                      _split.value,
                                                  child: _FilmPiece(
                                                    width: pieceWidth,
                                                    height: pieceHeight,
                                                    color: [
                                                      AppColors.purple,
                                                      AppColors.violet,
                                                      AppColors.cyan,
                                                    ][i],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      // Scissors cut karta hua
                                      Positioned(
                                        top: 0,
                                        left: -context.sp(14) +
                                            (_scissorsMove.value * stripWidth),
                                        child: Opacity(
                                          opacity: scissorsOpacity,
                                          child: Transform.rotate(
                                            angle: -0.25 +
                                                math.sin(
                                                        _controller.value *
                                                            math.pi *
                                                            10) *
                                                    0.12,
                                            child: Icon(
                                              Icons.content_cut,
                                              color: Colors.white,
                                              size: context.sp(34),
                                              shadows: [
                                                Shadow(
                                                  color: AppColors.cyan
                                                      .withOpacity(0.8),
                                                  blurRadius: 18,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: context.sp(30)),

                            // ---- Logo ----
                            Transform.scale(
                              scale: _logoPop.value.clamp(0.0, 1.2),
                              child: Container(
                                width: context.sp(82),
                                height: context.sp(82),
                                decoration: BoxDecoration(
                                  gradient: AppColors.mainGradient,
                                  borderRadius:
                                      BorderRadius.circular(context.sp(24)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.purple.withOpacity(0.55),
                                      blurRadius: 32,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: context.sp(48),
                                ),
                              ),
                            ),
                            SizedBox(height: context.sp(22)),

                            // ---- App name ----
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '5Sec Video Splitter',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: context.sp(31),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            )
                                .animate(delay: 1900.ms)
                                .fadeIn(duration: 500.ms)
                                .slideY(begin: 0.45, curve: Curves.easeOut),
                            SizedBox(height: context.sp(8)),
                            Text(
                              'Har video, 5-5 second ke HD parts mein',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: context.sp(14.5),
                                fontWeight: FontWeight.w500,
                              ),
                            )
                                .animate(delay: 2150.ms)
                                .fadeIn(duration: 500.ms)
                                .slideY(begin: 0.45, curve: Curves.easeOut),
                            SizedBox(height: context.sp(36)),

                            // ---- Loading line ----
                            Container(
                              width: context.sp(150),
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: _controller.value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: AppColors.mainGradient,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.16),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.15, 1.15),
          duration: 2200.ms,
          curve: Curves.easeInOut,
        );
  }
}

class _FilmPiece extends StatelessWidget {
  const _FilmPiece({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.85), width: 1.6),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _DotsRow(),
          Icon(
            Icons.play_circle_outline_rounded,
            color: Colors.white.withOpacity(0.9),
            size: height * 0.28,
          ),
          const _DotsRow(),
        ],
      ),
    );
  }
}

class _DotsRow extends StatelessWidget {
  const _DotsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
