import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../controllers/split_controller.dart';
import '../core/app_colors.dart';
import '../core/responsive.dart';
import '../widgets/vip_button.dart';
import 'home_screen.dart';
import 'parts_screen.dart';
import 'processing_screen.dart';

/// Step 2: video preview + part duration + quality mode + parts summary.
/// Split button asli FFmpeg engine se connect hai (Step 3).
class PreviewScreen extends GetView<SplitController> {
  const PreviewScreen({super.key});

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
                _buildTopBar(context),
                SizedBox(height: context.sp(20)),
                _buildVideoCard(context),
                SizedBox(height: context.sp(14)),
                _buildProgress(context),
                SizedBox(height: context.sp(16)),
                _buildInfoChips(context),
                SizedBox(height: context.sp(26)),
                _sectionTitle(context, 'Part kitne second ka ho?'),
                SizedBox(height: context.sp(12)),
                _buildDurationSelector(context),
                SizedBox(height: context.sp(26)),
                _sectionTitle(context, 'Quality mode'),
                SizedBox(height: context.sp(12)),
                _buildModeCards(context),
                SizedBox(height: context.sp(22)),
                _buildSummary(context),
                SizedBox(height: context.sp(22)),
                VipButton(
                  text: 'Split Karo',
                  icon: Icons.content_cut,
                  onTap: () async {
                    Get.to(
                      () => const ProcessingScreen(),
                      transition: Transition.fadeIn,
                      duration: const Duration(milliseconds: 450),
                    );
                    final success = await controller.startSplit();
                    if (success) {
                      Get.off(
                        () => const PartsScreen(),
                        transition: Transition.rightToLeftWithFade,
                        duration: const Duration(milliseconds: 550),
                      );
                    } else if (controller.cancelRequested) {
                      // Cancel dabya tha — seedha Home page par,
                      // jahan se video select ki thi.
                      Get.offAll(
                        () => const HomeScreen(),
                        transition: Transition.fadeIn,
                        duration: const Duration(milliseconds: 450),
                      );
                    } else {
                      Get.back(); // fail ho to wapas Preview par
                    }
                  },
                )
                    .animate(delay: 650.ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.35, curve: Curves.easeOut),
                SizedBox(height: context.sp(10)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        PressableScale(
          onTap: () {
            controller.pausePlayer();
            Get.back();
          },
          child: Container(
            width: context.sp(44),
            height: context.sp(44),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: context.sp(22),
            ),
          ),
        ),
        SizedBox(width: context.sp(14)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Video Preview',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.w900,
                ),
              ),
              Obx(
                () => Text(
                  controller.videoName.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: context.sp(12.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.3);
  }

  Widget _buildVideoCard(BuildContext context) {
    return PressableScale(
      onTap: controller.togglePlay,
      child: Container(
        height: (context.hp(38)).clamp(230.0, 400.0),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(context.sp(24)),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(context.sp(24)),
          child: Obx(() {
            if (controller.playerError.value) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (controller.thumbnailPath.value.isNotEmpty)
                    Image.file(
                      File(controller.thumbnailPath.value),
                      fit: BoxFit.cover,
                      key: ValueKey(controller.thumbnailPath.value),
                    )
                  else
                    Center(
                      child: Icon(
                        Icons.movie_rounded,
                        color: AppColors.cyan,
                        size: context.sp(58),
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.85),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    left: context.sp(18),
                    right: context.sp(18),
                    bottom: context.sp(16),
                    child: Column(
                      children: [
                        Text(
                          'Preview is phone par nahi chal raha',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: context.sp(15.5),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: context.sp(5)),
                        Text(
                          'Fikar na karo — split phir bhi original '
                          'HD quality mein ho jayega.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: context.sp(12.5),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            if (!controller.isPlayerReady.value ||
                controller.player == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.cyan),
              );
            }

            final aspect = controller.player!.value.aspectRatio;
            return Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: AspectRatio(
                    aspectRatio: aspect == 0 ? 16 / 9 : aspect,
                    child: VideoPlayer(controller.player!),
                  ),
                ),
                // Play / pause overlay
                AnimatedOpacity(
                  opacity: controller.isPlaying.value ? 0 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: AnimatedScale(
                    scale: controller.isPlaying.value ? 0.7 : 1,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: context.sp(72),
                      height: context.sp(72),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.mainGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purple.withOpacity(0.55),
                            blurRadius: 26,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: context.sp(42),
                      ),
                    ),
                  ),
                ),
                if (controller.isBuffering.value)
                  const Positioned(
                    bottom: 14,
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: AppColors.cyan,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    )
        .animate(delay: 120.ms)
        .fadeIn(duration: 550.ms)
        .scale(begin: const Offset(0.96, 0.96), curve: Curves.easeOut);
  }

  Widget _buildProgress(BuildContext context) {
    return Obx(() {
      final total = controller.duration.value.inMilliseconds / 1000;
      final current = controller.position.value.inMilliseconds / 1000;

      return Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.cyan,
              inactiveTrackColor: Colors.white.withOpacity(0.15),
              thumbColor: Colors.white,
              overlayColor: AppColors.cyan.withOpacity(0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: total == 0 ? 0 : current.clamp(0, total),
              max: total == 0 ? 1 : total,
              onChanged: controller.playerError.value
                  ? null
                  : controller.seekToSeconds,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.sp(6)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.formatDuration(controller.position.value),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  controller.formatDuration(controller.duration.value),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }).animate(delay: 220.ms).fadeIn(duration: 500.ms);
  }

  Widget _buildInfoChips(BuildContext context) {
    return Obx(
      () => Wrap(
        spacing: context.sp(10),
        runSpacing: context.sp(10),
        children: [
          _InfoChip(
            icon: Icons.timer_rounded,
            label: controller.formatDuration(controller.duration.value),
          ),
          _InfoChip(
            icon: Icons.hd_rounded,
            label: controller.resolutionLabel,
          ),
          _InfoChip(
            icon: Icons.folder_rounded,
            label: controller.formatSize(controller.fileSize.value),
          ),
        ],
      ),
    ).animate(delay: 300.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: context.sp(17),
        fontWeight: FontWeight.w900,
      ),
    ).animate(delay: 360.ms).fadeIn(duration: 450.ms).slideX(begin: -0.08);
  }

  Widget _buildDurationSelector(BuildContext context) {
    // 5 se 10 second tak har option: jo select karo, poori video ke
    // utne-utne second ke parts banenge (aakhri part chota ho sakta hai).
    const options = [5, 6, 7, 8, 9, 10];

    Widget optionButton(int seconds) {
      final selected = controller.selectedSeconds.value == seconds;
      return Expanded(
        child: PressableScale(
          onTap: () => controller.changeSeconds(seconds),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            height: context.sp(56),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.mainGradient : null,
              color: selected ? null : AppColors.surface,
              borderRadius: BorderRadius.circular(context.sp(16)),
              border: Border.all(
                color: selected
                    ? Colors.transparent
                    : Colors.white.withOpacity(0.1),
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.purple.withOpacity(0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$seconds sec',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              optionButton(options[0]),
              SizedBox(width: context.sp(10)),
              optionButton(options[1]),
              SizedBox(width: context.sp(10)),
              optionButton(options[2]),
            ],
          ),
          SizedBox(height: context.sp(10)),
          Row(
            children: [
              optionButton(options[3]),
              SizedBox(width: context.sp(10)),
              optionButton(options[4]),
              SizedBox(width: context.sp(10)),
              optionButton(options[5]),
            ],
          ),
          SizedBox(height: context.sp(10)),
          // Custom seconds button — user khud likhe kitne second ke parts chahiye
          PressableScale(
            onTap: () => _showCustomSecondsDialog(context),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              height: context.sp(56),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient:
                    controller.isCustomSelected ? AppColors.mainGradient : null,
                color: controller.isCustomSelected ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(context.sp(16)),
                border: Border.all(
                  color: controller.isCustomSelected
                      ? Colors.transparent
                      : AppColors.cyan.withOpacity(0.55),
                  width: 1.4,
                ),
                boxShadow: controller.isCustomSelected
                    ? [
                        BoxShadow(
                          color: AppColors.purple.withOpacity(0.45),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.edit_rounded,
                    color: controller.isCustomSelected
                        ? Colors.white
                        : AppColors.cyan,
                    size: context.sp(20),
                  ),
                  SizedBox(width: context.sp(8)),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        controller.isCustomSelected
                            ? 'Custom: ${controller.customSeconds.value} sec select hai'
                            : 'Apne Seconds Khud Likho',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: context.sp(12)),
          Row(
            children: [
              Icon(
                Icons.content_cut_rounded,
                color: AppColors.cyan,
                size: context.sp(17),
              ),
              SizedBox(width: context.sp(7)),
              Expanded(
                child: Text(
                  '${controller.selectedSeconds.value} second select hai — '
                  'poori video ke ${controller.selectedSeconds.value}-'
                  '${controller.selectedSeconds.value} second ke parts banenge',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 420.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }

  /// Custom seconds likhne wala dialog (maslan 15, 30, 60...).
  Future<void> _showCustomSecondsDialog(BuildContext context) async {
    final textController = TextEditingController(
      text: controller.customSeconds.value?.toString() ?? '',
    );
    String? errorText;

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Kitne second ke parts?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apne seconds likho, poori video ke utne-utne '
                'second ke parts ban jayenge.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  hintText: 'Maslan: 15',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  suffixText: 'second',
                  suffixStyle: const TextStyle(color: AppColors.cyan),
                  errorText: errorText,
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                final value = int.tryParse(textController.text.trim());
                if (value == null || value < 1 || value > 3600) {
                  setDialogState(
                    () => errorText = '1 se 3600 ke darmiyan seconds likho',
                  );
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: const Text(
                'Select Karo',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      controller.setCustomSeconds(result);
    }
  }

  Widget _buildModeCards(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          _ModeCard(
            title: 'Exact HD',
            badge: 'RECOMMENDED',
            subtitle:
                'Har part bilkul utne hi second ka, quality HD same',
            icon: Icons.hd_rounded,
            selected: controller.exactHd.value,
            onTap: () => controller.changeMode(true),
          ),
          SizedBox(height: context.sp(12)),
          _ModeCard(
            title: 'Original Fast',
            badge: null,
            subtitle:
                '100% original quality, bohat fast — lekin part 4-7 sec ka bhi ho sakta hai',
            icon: Icons.bolt_rounded,
            selected: !controller.exactHd.value,
            onTap: () => controller.changeMode(false),
          ),
        ],
      ),
    ).animate(delay: 500.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }

  Widget _buildSummary(BuildContext context) {
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: EdgeInsets.all(context.sp(18)),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(context.sp(20)),
          border: Border.all(color: AppColors.cyan.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: context.sp(50),
              height: context.sp(50),
              decoration: BoxDecoration(
                gradient: AppColors.mainGradient,
                borderRadius: BorderRadius.circular(context.sp(16)),
              ),
              child: Icon(
                Icons.content_cut,
                color: Colors.white,
                size: context.sp(26),
              ),
            ),
            SizedBox(width: context.sp(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.partsCount} parts banenge',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: context.sp(16.5),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: context.sp(3)),
                  Text(
                    controller.partsBreakdown.isEmpty
                        ? 'Video load ho rahi hai...'
                        : '${controller.partsBreakdown} second',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: context.sp(13),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 580.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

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
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? badge;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        width: double.infinity,
        padding: EdgeInsets.all(context.sp(16)),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.purple.withOpacity(0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(context.sp(20)),
          border: Border.all(
            color: selected
                ? AppColors.violet
                : Colors.white.withOpacity(0.1),
            width: selected ? 1.8 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.purple.withOpacity(0.35),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: context.sp(48),
              height: context.sp(48),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.mainGradient : null,
                color: selected ? null : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(context.sp(15)),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: context.sp(26),
              ),
            ),
            SizedBox(width: context.sp(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.mainGradient,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            badge!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: context.sp(9.5),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: context.sp(4)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: context.sp(12.5),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: context.sp(10)),
            AnimatedScale(
              scale: selected ? 1 : 0.75,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: selected
                    ? AppColors.cyan
                    : Colors.white.withOpacity(0.35),
                size: context.sp(27),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
