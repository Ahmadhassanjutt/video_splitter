import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../controllers/split_controller.dart';
import '../core/app_colors.dart';
import '../core/responsive.dart';
import '../widgets/vip_button.dart';

/// Split chalte hue animated progress screen.
class ProcessingScreen extends GetView<SplitController> {
  const ProcessingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.bgGradient),
          child: SafeArea(
            child: ResponsiveCenter(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: context.pagePadding,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          constraints.maxHeight - context.pagePadding.vertical,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animated scissors badge
                        Container(
                          width: context.sp(104),
                          height: context.sp(104),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.mainGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.purple.withOpacity(0.55),
                                blurRadius: 36,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.content_cut,
                            color: Colors.white,
                            size: context.sp(52),
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.09, 1.09),
                              duration: 900.ms,
                              curve: Curves.easeInOut,
                            )
                            .rotate(
                              begin: -0.04,
                              end: 0.04,
                              duration: 900.ms,
                              curve: Curves.easeInOut,
                            ),
                        SizedBox(height: context.sp(30)),
                        Text(
                          'Parts ban rahe hain...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: context.sp(25),
                            fontWeight: FontWeight.w900,
                          ),
                        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.3),
                        SizedBox(height: context.sp(10)),
                        Obx(
                          () => Text(
                            '${controller.partsCount} parts • '
                            '${controller.selectedSeconds.value} sec each • '
                            '${controller.exactHd.value ? 'Exact HD' : 'Original Fast'}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ).animate(delay: 140.ms).fadeIn(duration: 500.ms),
                        SizedBox(height: context.sp(38)),

                        // Percent
                        Obx(
                          () => Text(
                            '${(controller.splitProgress.value * 100).round()}%',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: context.sp(52),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        SizedBox(height: context.sp(18)),

                        // Gradient progress bar
                        Obx(
                          () => Container(
                            height: context.sp(14),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: controller.splitProgress.value
                                  .clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: AppColors.mainGradient,
                                  borderRadius: BorderRadius.circular(99),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.cyan.withOpacity(0.45),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                            .animate(delay: 260.ms)
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.4),
                        SizedBox(height: context.sp(16)),
                        Obx(
                          () => Text(
                            _statusText(controller.splitProgress.value),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: context.sp(13.5),
                            ),
                          ),
                        ),
                        SizedBox(height: context.sp(44)),

                        // Cancel button
                        Obx(
                          () => PressableScale(
                            onTap: () {
                              if (!controller.isCancelling.value) {
                                controller.cancelSplit();
                              }
                            },
                          child: Container(
                            height: context.sp(54),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius:
                                  BorderRadius.circular(context.sp(18)),
                              border: Border.all(
                                color: AppColors.pink.withOpacity(0.65),
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.close_rounded,
                                  color: AppColors.pink,
                                  size: context.sp(22),
                                ),
                                SizedBox(width: context.sp(8)),
                                Text(
                                  controller.isCancelling.value
                                      ? 'Cancel ho raha hai...'
                                      : 'Cancel Karo',
                                  style: TextStyle(
                                    color: AppColors.pink,
                                    fontSize: context.sp(16),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(delay: 380.ms)
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.35),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _statusText(double progress) {
    if (progress < 0.05) return 'running form main hai...';
    if (progress < 0.5) return 'Video cut ho rahi hai, quality HD rakhi hai...';
    if (progress < 0.9) return 'Aakhri parts ban rahe hain...';
    if (progress < 1) return 'Bas khatam honay wala hai...';
    return 'Ho gaya!';
  }
}
