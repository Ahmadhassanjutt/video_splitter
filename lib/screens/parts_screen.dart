import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../controllers/split_controller.dart';
import '../core/app_colors.dart';
import '../core/responsive.dart';
import '../models/video_part.dart';
import '../widgets/vip_button.dart';
import 'home_screen.dart';

/// Bane hue parts: thumbnail, play, gallery save aur share — sab animated.
class PartsScreen extends GetView<SplitController> {
  const PartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: ResponsiveCenter(
            child: Column(
              children: [
                Padding(
                  padding: context.pagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: context.sp(52),
                            height: context.sp(52),
                            decoration: BoxDecoration(
                              gradient: AppColors.mainGradient,
                              borderRadius:
                                  BorderRadius.circular(context.sp(17)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.purple.withOpacity(0.45),
                                  blurRadius: 22,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: context.sp(30),
                            ),
                          )
                              .animate()
                              .scale(
                                begin: const Offset(0.5, 0.5),
                                curve: Curves.elasticOut,
                                duration: 800.ms,
                              )
                              .fadeIn(duration: 300.ms),
                          SizedBox(width: context.sp(14)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(
                                  () => Text(
                                    '${controller.parts.length} Parts Tayyar!',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: context.sp(23),
                                      fontWeight: FontWeight.w900,
                                    ),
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
                      ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.25),
                      SizedBox(height: context.sp(18)),
                      Obx(
                        () => VipButton(
                          text: controller.isSavingAll.value
                              ? 'Save ho rahe hain...'
                              : 'Saare Parts Gallery Mein Save Karo',
                          icon: Icons.download_rounded,
                          onTap: controller.isSavingAll.value
                              ? () {}
                              : controller.saveAllParts,
                        ),
                      )
                          .animate(delay: 150.ms)
                          .fadeIn(duration: 500.ms)
                          .slideY(begin: 0.3),
                      SizedBox(height: context.sp(12)),
                      PressableScale(
                        onTap: () {
                          // Nayi video se pehle purane parts saaf —
                          // app ka size kabhi barhta nahi rahega.
                          controller.cleanupParts();
                          Get.offAll(
                            () => const HomeScreen(),
                            transition: Transition.fadeIn,
                            duration: const Duration(milliseconds: 500),
                          );
                        },
                        child: Container(
                          height: context.sp(52),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(context.sp(18)),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.video_library_rounded,
                                color: AppColors.cyan,
                                size: context.sp(22),
                              ),
                              SizedBox(width: context.sp(10)),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Nayi Video Split Karo',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: context.sp(15.5),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: 250.ms)
                          .fadeIn(duration: 500.ms)
                          .slideY(begin: 0.3),
                    ],
                  ),
                ),
                Expanded(
                  child: Obx(
                    () => ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        context.pagePadding.left,
                        0,
                        context.pagePadding.right,
                        context.sp(24),
                      ),
                      itemCount: controller.parts.length,
                      itemBuilder: (context, index) {
                        final part = controller.parts[index];
                        final delay = (index * 90).clamp(0, 720);
                        return Padding(
                          padding: EdgeInsets.only(bottom: context.sp(12)),
                          child: _PartCard(part: part),
                        )
                            .animate(delay: delay.ms)
                            .fadeIn(duration: 450.ms)
                            .slideX(begin: 0.14, curve: Curves.easeOut);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PartCard extends GetView<SplitController> {
  const _PartCard({required this.part});

  final VideoPart part;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.sp(13)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(context.sp(20)),
        border: Border.all(color: Colors.white.withOpacity(0.09)),
      ),
      child: Row(
        children: [
          PressableScale(
            onTap: () => _playPart(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.sp(15)),
              child: SizedBox(
                width: context.sp(74),
                height: context.sp(62),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Obx(() {
                      final thumb = controller.partThumbnails[part.index];
                      if (thumb == null || thumb.isEmpty) {
                        return Container(
                          decoration: const BoxDecoration(
                            gradient: AppColors.mainGradient,
                          ),
                          child: Center(
                            child: Text(
                              part.index.toString().padLeft(2, '0'),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: context.sp(20),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        );
                      }
                      return Image.file(
                        File(thumb),
                        fit: BoxFit.cover,
                        key: ValueKey(thumb),
                      );
                    }),
                    Container(color: Colors.black.withOpacity(0.25)),
                    Center(
                      child: Container(
                        width: context.sp(32),
                        height: context.sp(32),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: context.sp(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: context.sp(13)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.label,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: context.sp(16.5),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: context.sp(3)),
                Text(
                  '${controller.partDurationLabel(part)}'
                  ' • ${controller.formatSize(part.sizeBytes)}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: context.sp(12.5),
                  ),
                ),
                Obx(() {
                  if (!controller.savedPartIndexes.contains(part.index)) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: context.sp(4)),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.cyan,
                          size: context.sp(15),
                        ),
                        SizedBox(width: context.sp(4)),
                        Text(
                          'Gallery mein save hai',
                          style: TextStyle(
                            color: AppColors.cyan,
                            fontSize: context.sp(11.5),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          PressableScale(
            onTap: () => controller.sharePart(part),
            child: Container(
              width: context.sp(44),
              height: context.sp(44),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(context.sp(14)),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Icon(
                Icons.share_rounded,
                color: AppColors.textPrimary,
                size: context.sp(21),
              ),
            ),
          ),
          SizedBox(width: context.sp(9)),
          Obx(() {
            final saving = controller.savingPartIndex.value == part.index;
            final saved = controller.savedPartIndexes.contains(part.index);
            return PressableScale(
              onTap: saving ? () {} : () => controller.savePart(part),
              child: Container(
                width: context.sp(44),
                height: context.sp(44),
                decoration: BoxDecoration(
                  gradient: AppColors.mainGradient,
                  borderRadius: BorderRadius.circular(context.sp(14)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withOpacity(0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: saving
                    ? Padding(
                        padding: EdgeInsets.all(context.sp(12)),
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Icon(
                        saved ? Icons.check_rounded : Icons.download_rounded,
                        color: Colors.white,
                        size: context.sp(22),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _playPart(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (_) => _PartPlayerDialog(part: part),
    );
  }
}

/// Part play karne wala dialog. Decoder fail ho to thumbnail + message.
class _PartPlayerDialog extends StatefulWidget {
  const _PartPlayerDialog({required this.part});

  final VideoPart part;

  @override
  State<_PartPlayerDialog> createState() => _PartPlayerDialogState();
}

class _PartPlayerDialogState extends State<_PartPlayerDialog> {
  VideoPlayerController? _player;
  bool _ready = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final player = VideoPlayerController.file(File(widget.part.path));
    _player = player;
    player.addListener(_onUpdate);
    try {
      await player.initialize();
      if (!mounted) return;
      if (player.value.hasError) {
        setState(() => _error = true);
        return;
      }
      setState(() => _ready = true);
      await player.play();
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  void _onUpdate() {
    final player = _player;
    if (player == null || !mounted) return;
    if (player.value.hasError && !_error) {
      setState(() {
        _error = true;
        _ready = false;
      });
    }
  }

  @override
  void dispose() {
    _player?.removeListener(_onUpdate);
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SplitController>();
    final thumb = controller.partThumbnails[widget.part.index];

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.all(context.sp(20)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.sp(24)),
      ),
      child: Padding(
        padding: EdgeInsets.all(context.sp(18)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.part.label,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: context.sp(19),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                PressableScale(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: context.sp(26),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.sp(14)),
            ClipRRect(
              borderRadius: BorderRadius.circular(context.sp(18)),
              child: AspectRatio(
                aspectRatio: _ready && _player != null
                    ? _player!.value.aspectRatio
                    : 16 / 10,
                child: Container(
                  color: Colors.black,
                  child: _error
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            if (thumb != null && thumb.isNotEmpty)
                              Image.file(File(thumb), fit: BoxFit.cover),
                            Container(color: Colors.black.withOpacity(0.45)),
                            Center(
                              child: Padding(
                                padding: EdgeInsets.all(context.sp(18)),
                                child: Text(
                                  'Ye part is phone par play nahi ho raha, '
                                  'lekin gallery mein save karke wahan chalega.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: context.sp(13.5),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : _ready && _player != null
                          ? GestureDetector(
                              onTap: () {
                                final player = _player!;
                                if (player.value.isPlaying) {
                                  player.pause();
                                } else {
                                  player.play();
                                }
                                setState(() {});
                              },
                              child: VideoPlayer(_player!),
                            )
                          : const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.cyan,
                              ),
                            ),
                ),
              ),
            ),
            SizedBox(height: context.sp(16)),
            Row(
              children: [
                Expanded(
                  child: VipButton(
                    text: 'Gallery Mein Save',
                    icon: Icons.download_rounded,
                    onTap: () {
                      Navigator.of(context).pop();
                      controller.savePart(widget.part);
                    },
                  ),
                ),
                SizedBox(width: context.sp(12)),
                PressableScale(
                  onTap: () => controller.sharePart(widget.part),
                  child: Container(
                    width: context.sp(54),
                    height: context.sp(54),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(context.sp(17)),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Icon(
                      Icons.share_rounded,
                      color: AppColors.textPrimary,
                      size: context.sp(24),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(
          begin: const Offset(0.92, 0.92),
          curve: Curves.easeOutBack,
          duration: 400.ms,
        );
  }
}
