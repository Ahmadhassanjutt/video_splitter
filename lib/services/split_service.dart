import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/return_code.dart';
import 'package:path_provider/path_provider.dart';

import '../models/video_part.dart';

class SplitCancelledException implements Exception {
  const SplitCancelledException();
}

/// Asli split engine — FFmpeg yahan chalta hai.
class SplitService {
  /// Video ko [seconds] ke parts mein kaat kar parts ki list deta hai.
  ///
  /// [exactHd] true  -> har part bilkul [seconds] ka, resolution/FPS original,
  ///                    CRF 18 (dekhne mein same HD quality).
  /// [exactHd] false -> lossless copy, bohat fast, lekin cut keyframe par
  ///                    lagega is liye part chota/bara ho sakta hai.
  Future<List<VideoPart>> splitVideo({
    required String inputPath,
    required int seconds,
    required bool exactHd,
    required int totalDurationMs,
    void Function(double progress)? onProgress,
    void Function(int sessionId)? onSessionStarted,
  }) async {
    // Parts app ki permanent memory mein NAHI, temporary (cache) folder
    // mein bante hain. Har naye split se pehle purane parts delete ho
    // jate hain, is liye app ka size barhta nahi rehta. Gallery mein
    // save karne par parts phone ki memory mein chale jate hain.
    await cleanupOldParts();
    final temp = await getTemporaryDirectory();
    final outDir = Directory('${temp.path}/split_parts');
    await outDir.create(recursive: true);

    final pattern = '${outDir.path}/part_%03d.mp4';
    final input = _quote(inputPath);
    final output = _quote(pattern);

    final command = exactHd
        ? '-y -i $input -map 0:v:0 -map 0:a? '
            '-c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p '
            '-force_key_frames "expr:gte(t,n_forced*$seconds)" '
            '-c:a aac -b:a 192k '
            '-f segment -segment_time $seconds '
            '-segment_time_delta 0.05 -reset_timestamps 1 $output'
        : '-y -i $input -map 0:v:0 -map 0:a? -c copy '
            '-f segment -segment_time $seconds '
            '-segment_time_delta 0.05 -reset_timestamps 1 $output';

    final completer = Completer<List<VideoPart>>();

    final session = await FFmpegKit.executeAsync(
      command,
      (session) async {
        final returnCode = await session.getReturnCode();

        if (ReturnCode.isSuccess(returnCode)) {
          onProgress?.call(1);
          completer.complete(await _collectParts(outDir));
        } else if (ReturnCode.isCancel(returnCode)) {
          // Cancel par aadhe bane parts bhi delete kar do.
          await cleanupOldParts();
          completer.completeError(const SplitCancelledException());
        } else {
          await cleanupOldParts();
          completer.completeError(
            Exception(
              'FFmpeg fail ho gaya '
              '(code: ${returnCode?.getValue() ?? 'unknown'})',
            ),
          );
        }
      },
      null, // logs callback — abhi zaroorat nahi
      (statistics) {
        if (totalDurationMs <= 0) return;
        final progress =
            (statistics.getTime() / totalDurationMs).clamp(0.0, 0.99);
        onProgress?.call(progress.toDouble());
      },
    );

    final sessionId = session.getSessionId();
    if (sessionId != null) {
      onSessionStarted?.call(sessionId);
    }
    return completer.future;
  }

  /// Purane saare parts aur thumbnails delete karo.
  /// Purani version app ki documents memory mein parts rakhti thi,
  /// wo bhi yahan saaf ho jate hain — app ka size wapas kam ho jata hai.
  static Future<void> cleanupOldParts() async {
    try {
      final documents = await getApplicationDocumentsDirectory();
      final legacy = Directory('${documents.path}/split_parts');
      if (await legacy.exists()) {
        await legacy.delete(recursive: true);
      }
    } catch (_) {}
    try {
      final temp = await getTemporaryDirectory();
      final current = Directory('${temp.path}/split_parts');
      if (await current.exists()) {
        await current.delete(recursive: true);
      }
      // Purane preview/part thumbnails bhi saaf karo.
      await for (final entity in temp.list()) {
        final name = entity.path.split('/').last;
        if (entity is File &&
            (name.startsWith('preview_') || name.startsWith('part_thumb_'))) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  Future<void> cancelSession(int sessionId) {
    return FFmpegKit.cancel(sessionId);
  }

  Future<List<VideoPart>> _collectParts(Directory outDir) async {
    final files = outDir
        .listSync()
        .whereType<File>()
        .where((file) => file.path.toLowerCase().endsWith('.mp4'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    if (files.isEmpty) {
      throw Exception('Koi part nahi bana, video dobara try karo');
    }

    final parts = <VideoPart>[];
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      parts.add(
        VideoPart(
          index: i + 1,
          path: file.path,
          name: file.path.split('/').last,
          sizeBytes: await file.length(),
        ),
      );
    }
    return parts;
  }

  /// Path mein spaces hon to bhi command na toote.
  String _quote(String path) => '"${path.replaceAll('"', '')}"';
}
