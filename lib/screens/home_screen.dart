import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../controllers/split_controller.dart';
import '../core/app_colors.dart';
import '../core/responsive.dart';
import '../widgets/vip_button.dart';
import 'preview_screen.dart';

/// Home screen — upload card / button se video pick hoti hai,
/// phir animated transition ke saath Preview screen khulti hai.
class HomeScreen extends GetView<SplitController> {
  const HomeScreen({super.key});

  Future<void> _pickAndOpen() async {
    final picked = await controller.pickVideo();
    if (!picked) return;
    Get.to(
      () => const PreviewScreen(),
      transition: Transition.rightToLeftWithFade,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: ResponsiveCenter(
            child: ListView(
              padding: context.pagePadding,
              children: [
                // ---- Header ----
                Row(
                  children: [
                    Container(
                      width: context.sp(48),
                      height: context.sp(48),
                      decoration: BoxDecoration(
                        gradient: AppColors.mainGradient,
                        borderRadius: BorderRadius.circular(context.sp(15)),
                      ),
                      child: Icon(
                        Icons.content_cut,
                        color: Colors.white,
                        size: context.sp(26),
                      ),
                    ),
                    SizedBox(width: context.sp(13)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '5Sec Video Splitter',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: context.sp(20),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Text(
                            'HD quality • Exact 5 second parts',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: context.sp(12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(duration: 450.ms)
                    .slideY(begin: -0.35, curve: Curves.easeOut),
                SizedBox(height: context.sp(28)),

                Text(
                  'Video ko parts mein\nkaato, seconds mein.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: context.sp(29),
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                  ),
                )
                    .animate(delay: 120.ms)
                    .fadeIn(duration: 500.ms)
                    .slideX(begin: -0.12, curve: Curves.easeOut),
                SizedBox(height: context.sp(24)),

                // ---- Upload card ----
                PressableScale(
                  onTap: _pickAndOpen,
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: (context.hp(30)).clamp(210.0, 290.0),
                    ),
                    width: double.infinity,
                    padding: EdgeInsets.all(context.sp(22)),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.055),
                      borderRadius: BorderRadius.circular(context.sp(26)),
                      border: Border.all(
                        color: AppColors.cyan.withOpacity(0.55),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: context.sp(84),
                          height: context.sp(84),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.mainGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.cyan.withOpacity(0.4),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.cloud_upload_rounded,
                            color: Colors.white,
                            size: context.sp(42),
                          ),
                        )
                            .animate(
                              onPlay: (c) => c.repeat(reverse: true),
                            )
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.08, 1.08),
                              duration: 1100.ms,
                              curve: Curves.easeInOut,
                            ),
                        SizedBox(height: context.sp(18)),
                        Text(
                          'Video yahan upload karo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: context.sp(18),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: context.sp(6)),
                        Text(
                          'MP4, MOV, MKV — original HD quality mein parts banenge',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: context.sp(13),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    .animate(delay: 240.ms)
                    .fadeIn(duration: 550.ms)
                    .slideY(begin: 0.16, curve: Curves.easeOut),
                SizedBox(height: context.sp(20)),

                // ---- Feature chips ----
                Wrap(
                  spacing: context.sp(10),
                  runSpacing: context.sp(10),
                  children: [
                    _FeatureChip(
                      icon: Icons.timer_rounded,
                      label: 'Exact 5 Sec',
                      delay: 360,
                    ),
                    _FeatureChip(
                      icon: Icons.hd_rounded,
                      label: 'HD Quality',
                      delay: 450,
                    ),
                    _FeatureChip(
                      icon: Icons.download_rounded,
                      label: 'Alag Download',
                      delay: 540,
                    ),
                  ],
                ),
                SizedBox(height: context.sp(28)),

                Obx(
                  () => VipButton(
                    text: controller.isPicking.value
                        ? 'Video load ho rahi hai...'
                        : 'Video Upload Karo',
                    icon: Icons.video_library_rounded,
                    onTap: _pickAndOpen,
                  ),
                )
                    .animate(delay: 620.ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.35, curve: Curves.easeOut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.delay,
  });

  final IconData icon;
  final String label;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sp(14),
        vertical: context.sp(10),
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.cyan, size: context.sp(18)),
          SizedBox(width: context.sp(7)),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    )
        .animate(delay: delay.ms)
        .fadeIn(duration: 450.ms)
        .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack);
  }
}
