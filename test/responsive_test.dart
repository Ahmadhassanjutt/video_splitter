import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:video_splitter/controllers/split_controller.dart';
import 'package:video_splitter/core/app_colors.dart';
import 'package:video_splitter/models/video_part.dart';
import 'package:video_splitter/screens/home_screen.dart';
import 'package:video_splitter/screens/parts_screen.dart';
import 'package:video_splitter/screens/preview_screen.dart';
import 'package:video_splitter/screens/processing_screen.dart';
import 'package:video_splitter/screens/splash_screen.dart';

/// Har screen har mobile size par — vertical aur horizontal dono —
/// bina overflow error ke render honi chahiye.
void main() {
  const sizes = <String, Size>{
    'chota phone vertical 320x568': Size(320, 568),
    'aam phone vertical 360x800': Size(360, 800),
    'bara phone vertical 412x915': Size(412, 915),
    'chota phone horizontal 568x320': Size(568, 320),
    'aam phone horizontal 800x360': Size(800, 360),
    'bara phone horizontal 915x412': Size(915, 412),
  };

  SplitController seedController() {
    Get.reset();
    final controller = Get.put<SplitController>(SplitController());
    controller.videoPath.value = '/tmp/dummy.mp4';
    controller.videoName.value = 'meri-lambi-video-ka-naam-final-hd.mp4';
    controller.fileSize.value = 48 * 1024 * 1024;
    controller.duration.value = const Duration(seconds: 65);
    controller.videoWidth.value = 1920;
    controller.videoHeight.value = 1080;
    controller.playerError.value = true;
    controller.splitProgress.value = 0.45;
    controller.parts.assignAll([
      for (var i = 1; i <= 13; i++)
        VideoPart(
          index: i,
          path: '/tmp/part_$i.mp4',
          name: 'part_$i.mp4',
          sizeBytes: 3 * 1024 * 1024,
        ),
    ]);
    return controller;
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Size size,
    Widget screen, {
    Duration extraPump = Duration.zero,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    seedController();
    await tester.pumpWidget(
      GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.bg,
          useMaterial3: true,
        ),
        home: screen,
      ),
    );
    // Animations ko aage barhao (repeat wali animations ki wajah se
    // pumpAndSettle istemal nahi kar sakte).
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 900));
    if (extraPump > Duration.zero) {
      await tester.pump(extraPump);
      await tester.pump(const Duration(milliseconds: 700));
    }
    expect(tester.takeException(), isNull);
  }

  for (final entry in sizes.entries) {
    testWidgets('Splash overflow nahi — ${entry.key}', (tester) async {
      await pumpScreen(
        tester,
        entry.value,
        const SplashScreen(),
        extraPump: const Duration(seconds: 3),
      );
    });

    testWidgets('Home overflow nahi — ${entry.key}', (tester) async {
      await pumpScreen(tester, entry.value, const HomeScreen());
    });

    testWidgets('Preview overflow nahi — ${entry.key}', (tester) async {
      await pumpScreen(tester, entry.value, const PreviewScreen());
    });

    testWidgets('Processing overflow nahi — ${entry.key}', (tester) async {
      await pumpScreen(tester, entry.value, const ProcessingScreen());
    });

    testWidgets('Parts overflow nahi — ${entry.key}', (tester) async {
      await pumpScreen(tester, entry.value, const PartsScreen());
    });
  }

  testWidgets('5 se 10 second ke saare options Preview par hain',
      (tester) async {
    await pumpScreen(tester, const Size(360, 800), const PreviewScreen());
    for (final seconds in [5, 6, 7, 8, 9, 10]) {
      expect(find.text('$seconds sec'), findsOneWidget);
    }
  });
}
