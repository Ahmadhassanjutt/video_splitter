import 'dart:io';
import 'dart:math' as math;

import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/return_code.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../core/app_colors.dart';
import '../models/video_part.dart';
import '../services/split_service.dart';

/// Poori app ki state yahan hai (GetX).
/// Step 2: video pick + preview. Step 3 mein split engine yahin lagega.
class SplitController extends GetxController {
  final videoPath = ''.obs;
  final videoName = ''.obs;
  final fileSize = 0.obs;

  /// Har part kitne second ka ho (default 5).
  final selectedSeconds = 5.obs;

  /// User ke khud likhe hue seconds (null = 5-10 wale button use ho rahe hain).
  final customSeconds = RxnInt();
  bool get isCustomSelected => customSeconds.value != null;

  /// true = Exact 5 Sec HD, false = Original Fast (lossless).
  final exactHd = true.obs;

  final isPicking = false.obs;
  final isPlayerReady = false.obs;

  /// Phone ka hardware decoder video na chala sake to true.
  /// Preview band ho jayega lekin split phir bhi hoga (FFmpeg software hai).
  final playerError = false.obs;

  /// FFmpeg se bana hua preview thumbnail — har phone par dikhta hai,
  /// chahe hardware decoder video preview na chala sake.
  final thumbnailPath = ''.obs;
  final isPlaying = false.obs;
  final isBuffering = false.obs;

  final position = Duration.zero.obs;
  final duration = Duration.zero.obs;
  final videoWidth = 0.obs;
  final videoHeight = 0.obs;

  VideoPlayerController? player;

  // ---- Split state (Step 3) ----
  final _splitService = SplitService();
  final isSplitting = false.obs;
  final splitProgress = 0.0.obs;
  final parts = <VideoPart>[].obs;

  /// Har part ka thumbnail (part index -> image path), FFmpeg se banta hai.
  final partThumbnails = <int, String>{}.obs;

  /// Jo parts gallery mein save ho chuke hain un ke index.
  final savedPartIndexes = <int>{}.obs;

  /// Jo part abhi save ho raha hai (null = koi nahi).
  final savingPartIndex = RxnInt();
  final isSavingAll = false.obs;
  int? _sessionId;
  bool _cancelRequested = false;
  bool get cancelRequested => _cancelRequested;

  /// Cancel button dabne ke baad true, taake button par
  /// "Cancel ho raha hai..." dikhe aur dobara tap na ho.
  final isCancelling = false.obs;

  bool get hasVideo => videoPath.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    // App khulte hi purane parts saaf kar do, taake app ka size
    // kabhi barhta na rahe (purani version ke parts bhi delete honge).
    SplitService.cleanupOldParts();
  }

  /// Current parts ki temporary files delete karo (gallery wali copy
  /// phone ki memory mein mehfooz rehti hai).
  Future<void> cleanupParts() async {
    await SplitService.cleanupOldParts();
    parts.clear();
    partThumbnails.clear();
    savedPartIndexes.clear();
  }

  bool isPartFileAvailable(VideoPart part) => File(part.path).existsSync();

  int get partsCount {
    if (duration.value == Duration.zero) return 0;
    return (duration.value.inMilliseconds / (selectedSeconds.value * 1000))
        .ceil();
  }

  /// Maslan 23 sec video, 5 sec parts -> "5 + 5 + 5 + 5 + 3"
  String get partsBreakdown {
    if (partsCount == 0) return '';
    final parts = <String>[];
    var remaining = duration.value.inMilliseconds / 1000;
    while (remaining > 0.01) {
      final part = math.min(selectedSeconds.value.toDouble(), remaining);
      parts.add(
        part == part.roundToDouble()
            ? part.toInt().toString()
            : part.toStringAsFixed(1),
      );
      remaining -= part;
      if (parts.length >= 12 && remaining > 0.01) {
        parts.add('...');
        break;
      }
    }
    return parts.join(' + ');
  }

  String get resolutionLabel {
    if (videoWidth.value == 0 || videoHeight.value == 0) return 'HD';
    return '${videoWidth.value} x ${videoHeight.value}';
  }

  Future<bool> pickVideo() async {
    if (isPicking.value) return false;
    isPicking.value = true;
    try {
      final file = await FilePicker.pickFile(type: FileType.video);
      if (file == null) return false; // user ne cancel kar diya

      final path = file.path;
      if (path == null || path.isEmpty) {
        _showError('Is video ka path nahi mila, doosri video try karo');
        return false;
      }

      videoPath.value = path;
      videoName.value = file.name;
      fileSize.value = file.lengthSync() ?? await file.length() ?? 0;

      await _initPlayer(path);
      return true;
    } catch (e) {
      _showError('Video select nahi ho saki, dobara try karo');
      return false;
    } finally {
      isPicking.value = false;
    }
  }

  Future<void> _initPlayer(String path) async {
    isPlayerReady.value = false;
    playerError.value = false;
    isPlaying.value = false;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    videoWidth.value = 0;
    videoHeight.value = 0;

    // Pehle FFprobe se duration/resolution lo — ye har phone par chalta hai,
    // chahe preview player fail ho jaye. Split ke liye yehi info chahiye.
    thumbnailPath.value = '';
    await _loadMetadataWithProbe(path);
    _generateThumbnail(path);

    await player?.dispose();
    final controller = VideoPlayerController.file(File(path));
    player = controller;
    controller.addListener(_onPlayerUpdate);

    try {
      await controller.initialize();
      if (controller.value.hasError) {
        playerError.value = true;
        return;
      }
      if (duration.value == Duration.zero) {
        duration.value = controller.value.duration;
      }
      if (videoWidth.value == 0) {
        videoWidth.value = controller.value.size.width.round();
        videoHeight.value = controller.value.size.height.round();
      }
      isPlayerReady.value = true;
    } catch (_) {
      // Kuch phones (khaas tor par purane MediaTek) ka hardware decoder
      // bari resolution wali video preview mein nahi chala pata.
      // Koi baat nahi — split FFmpeg se hoga, woh software decoding hai.
      playerError.value = true;
      isPlayerReady.value = false;
    }
  }

  Future<void> _loadMetadataWithProbe(String path) async {
    try {
      final session = await FFprobeKit.execute(
        '-v error -show_entries format=duration '
        '-show_entries stream=codec_type,width,height '
        '-of default=noprint_wrappers=1 "${path.replaceAll('"', '')}"',
      );
      final output = await session.getOutput();
      if (output == null) return;

      int? pendingWidth;
      int? pendingHeight;
      for (final line in output.split('\n')) {
        final parts = line.trim().split('=');
        if (parts.length != 2) continue;
        final key = parts[0].trim();
        final value = parts[1].trim();

        if (key == 'duration') {
          final seconds = double.tryParse(value);
          if (seconds != null && seconds > 0) {
            duration.value =
                Duration(milliseconds: (seconds * 1000).round());
          }
        } else if (key == 'width') {
          pendingWidth = int.tryParse(value);
        } else if (key == 'height') {
          pendingHeight = int.tryParse(value);
        } else if (key == 'codec_type' && value == 'video') {
          if (pendingWidth != null) videoWidth.value = pendingWidth;
          if (pendingHeight != null) videoHeight.value = pendingHeight;
        }
      }
    } catch (_) {
      // Probe fail ho to player se info lene ki koshish hogi.
    }
  }

  Future<void> _generateThumbnail(String path) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final thumbFile = File(
        '${tempDir.path}/preview_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final seekSeconds = duration.value.inSeconds > 2 ? 1 : 0;
      final session = await FFmpegKit.execute(
        '-y -ss $seekSeconds -i "${path.replaceAll('"', '')}" '
        '-frames:v 1 -vf scale=720:-2 -q:v 3 "${thumbFile.path}"',
      );
      final returnCode = await session.getReturnCode();
      if (ReturnCode.isSuccess(returnCode) &&
          await thumbFile.exists() &&
          await thumbFile.length() > 0) {
        thumbnailPath.value = thumbFile.path;
      }
    } catch (_) {
      // Thumbnail na bane to bhi split par koi asar nahi.
    }
  }

  void _onPlayerUpdate() {
    final value = player?.value;
    if (value == null) return;
    if (value.hasError) {
      playerError.value = true;
      isPlayerReady.value = false;
      isPlaying.value = false;
      isBuffering.value = false;
      return;
    }
    position.value = value.position;
    isPlaying.value = value.isPlaying;
    isBuffering.value = value.isBuffering;
  }

  Future<void> togglePlay() async {
    final controller = player;
    if (controller == null || !isPlayerReady.value) return;

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      // Video khatam ho chuki ho to shuru se chalao.
      if (controller.value.position >= controller.value.duration) {
        await controller.seekTo(Duration.zero);
      }
      await controller.play();
    }
  }

  Future<void> seekToSeconds(double seconds) async {
    await player?.seekTo(Duration(milliseconds: (seconds * 1000).round()));
  }

  Future<void> pausePlayer() async {
    await player?.pause();
  }

  void changeSeconds(int seconds) {
    customSeconds.value = null;
    selectedSeconds.value = seconds;
  }

  /// User khud seconds likhe (maslan 15, 30, 60) — poori video ke
  /// utne-utne second ke parts banenge.
  void setCustomSeconds(int seconds) {
    customSeconds.value = seconds;
    selectedSeconds.value = seconds;
  }

  void changeMode(bool exact) => exactHd.value = exact;

  /// Split shuru karo. Kamyaab ho to true, cancel/fail ho to false.
  Future<bool> startSplit() async {
    if (isSplitting.value || !hasVideo) return false;

    isSplitting.value = true;
    splitProgress.value = 0;
    parts.clear();
    partThumbnails.clear();
    savedPartIndexes.clear();
    _sessionId = null;
    _cancelRequested = false;
    isCancelling.value = false;
    await pausePlayer();

    try {
      final result = await _splitService.splitVideo(
        inputPath: videoPath.value,
        seconds: selectedSeconds.value,
        exactHd: exactHd.value,
        totalDurationMs: duration.value.inMilliseconds,
        onProgress: (progress) {
          if (progress > splitProgress.value) {
            splitProgress.value = progress;
          }
        },
        onSessionStarted: (sessionId) {
          _sessionId = sessionId;
          if (_cancelRequested) {
            _splitService.cancelSession(sessionId);
          }
        },
      );

      parts.assignAll(result);
      splitProgress.value = 1;
      _generatePartThumbnails(result);
      return true;
    } on SplitCancelledException {
      // Cancel par error nahi dikhana — seedha Home page par jana hai.
      return false;
    } catch (e) {
      _showError('Split fail ho gaya, doosri video try karo');
      return false;
    } finally {
      isSplitting.value = false;
      _sessionId = null;
    }
  }

  Future<void> cancelSplit() async {
    if (isCancelling.value) return;
    isCancelling.value = true;
    _cancelRequested = true;
    final sessionId = _sessionId;
    if (sessionId != null) {
      await _splitService.cancelSession(sessionId);
    }
  }


  Future<void> _generatePartThumbnails(List<VideoPart> result) async {
    final tempDir = await getTemporaryDirectory();
    for (final part in result) {
      try {
        final thumb = File(
          '${tempDir.path}/part_thumb_${part.index}_'
          '${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        final session = await FFmpegKit.execute(
          '-y -ss 0.5 -i "${part.path.replaceAll('"', '')}" '
          '-frames:v 1 -vf scale=360:-2 -q:v 4 "${thumb.path}"',
        );
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc) &&
            await thumb.exists() &&
            await thumb.length() > 0) {
          partThumbnails[part.index] = thumb.path;
        }
      } catch (_) {
        // Thumbnail na bane to number wala design dikhega.
      }
    }
  }

  /// Ek part gallery mein save karo (album: 5Sec Video Splitter).
  Future<void> savePart(VideoPart part) async {
    if (savingPartIndex.value != null || isSavingAll.value) return;
    savingPartIndex.value = part.index;
    try {
      await Gal.putVideo(part.path, album: '5Sec Video Splitter');
      savedPartIndexes.add(part.index);
      _showMessage(
        'Save ho gaya!',
        '${part.label} gallery ke "5Sec Video Splitter" album mein hai',
      );
    } on GalException catch (e) {
      _showError(
        e.type == GalExceptionType.permissionDenied
            ? 'Gallery permission nahi mili, settings se allow karo'
            : 'Save nahi ho saka, dobara try karo',
      );
    } catch (_) {
      _showError('Save nahi ho saka, dobara try karo');
    } finally {
      savingPartIndex.value = null;
    }
  }

  /// Saare parts ek saath gallery mein save karo.
  Future<void> saveAllParts() async {
    if (isSavingAll.value || parts.isEmpty) return;
    isSavingAll.value = true;
    var saved = 0;
    try {
      for (final part in parts) {
        if (savedPartIndexes.contains(part.index)) {
          saved++;
          continue;
        }
        await Gal.putVideo(part.path, album: '5Sec Video Splitter');
        savedPartIndexes.add(part.index);
        saved++;
      }
      // Gallery mein copy ho gaya (phone ki memory), ab app ke andar
      // wali temporary files delete kar do taake app ka size na barhe.
      for (final part in parts) {
        try {
          final file = File(part.path);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
      _showMessage(
        'Sab save ho gaye!',
        '$saved parts gallery ke "5Sec Video Splitter" album mein hain. '
            'App ki memory bhi free kar di hai.',
      );
    } catch (_) {
      _showError('Kuch parts save nahi hue ($saved/${parts.length} ho gaye)');
    } finally {
      isSavingAll.value = false;
    }
  }

  /// Ek part share karo (WhatsApp, Telegram, waghera).
  Future<void> sharePart(VideoPart part) async {
    if (!isPartFileAvailable(part)) {
      _showMessage(
        'Gallery mein hai',
        'Ye part gallery ke "5Sec Video Splitter" album mein save hai, '
            'wahan se share karo',
      );
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(part.path, mimeType: 'video/mp4')],
          text: '${part.label} — 5Sec Video Splitter se banaya',
        ),
      );
    } catch (_) {
      _showError('Share nahi ho saka');
    }
  }

  /// Ek part ki takreeban duration (sirf Exact HD mode mein pakki hai).
  String partDurationLabel(VideoPart part) {
    if (!exactHd.value) return 'Original quality';
    final totalSeconds = duration.value.inMilliseconds / 1000;
    final start = (part.index - 1) * selectedSeconds.value;
    final remaining = totalSeconds - start;
    final partSeconds = remaining >= selectedSeconds.value
        ? selectedSeconds.value.toDouble()
        : remaining;
    final label = partSeconds == partSeconds.roundToDouble()
        ? partSeconds.toInt().toString()
        : partSeconds.toStringAsFixed(1);
    return '$label sec • HD';
  }

  String formatDuration(Duration value) {
    final totalSeconds = value.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  String formatSize(int bytes) {
    if (bytes <= 0) return '—';
    const units = ['B', 'KB', 'MB', 'GB'];
    var size = bytes.toDouble();
    var unit = 0;
    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.toStringAsFixed(size >= 100 ? 0 : 1)} ${units[unit]}';
  }

  void _showMessage(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.surface,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 16,
      icon: const Icon(Icons.check_circle_rounded, color: AppColors.cyan),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Oops',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.surface,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 16,
    );
  }

  @override
  void onClose() {
    player?.removeListener(_onPlayerUpdate);
    player?.dispose();
    super.onClose();
  }
}
