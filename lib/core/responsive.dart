import 'package:flutter/material.dart';

/// Har mobile ke liye responsive sizes.
/// Base design width 390 (aam phone). Choti screen par sab chota,
/// bari screen / tablet par sab bara — lekin limit ke andar,
/// taake kisi bhi phone par overflow na aaye.
extension Responsive on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  bool get isSmallPhone => screenWidth < 360;
  bool get isTablet => screenWidth >= 600;

  /// 0.82 se 1.18 ke beech scale — font/icon/spacing sab is se multiply honge.
  /// Horizontal (landscape) mein height choti hoti hai, is liye scale
  /// width aur height dono ko dekh kar banta hai taake overflow na aaye.
  double get scale {
    final byWidth = screenWidth / 390;
    final byHeight = screenHeight / 700;
    final base = byWidth < byHeight ? byWidth : byHeight;
    return base.clamp(0.82, 1.18);
  }

  /// Responsive font / size.
  double sp(double value) => value * scale;

  /// Screen width ka percent.
  double wp(double percent) => screenWidth * percent / 100;

  /// Screen height ka percent.
  double hp(double percent) => screenHeight * percent / 100;

  EdgeInsets get pagePadding => EdgeInsets.symmetric(
        horizontal: isTablet ? 32 : 20 * scale,
        vertical: 16 * scale,
      );

  /// Tablet par content beech mein, zyada phaila hua nahi.
  double get contentMaxWidth => isTablet ? 560 : double.infinity;
}

/// Content ko center mein rakhta hai aur tablet par max width deta hai.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
        child: child,
      ),
    );
  }
}
