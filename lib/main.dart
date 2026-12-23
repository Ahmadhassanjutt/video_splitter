import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/split_controller.dart';
import 'core/app_colors.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Controller app shuru hone se pehle register karo,
  // taake har screen ko hamesha mil jaye.
  Get.put<SplitController>(SplitController(), permanent: true);
  runApp(const VideoSplitterApp());
}

class VideoSplitterApp extends StatelessWidget {
  const VideoSplitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '5Sec Video Splitter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.purple,
          secondary: AppColors.cyan,
          surface: AppColors.surface,
        ),
        useMaterial3: true,
      ),
      // Bari font setting wale phone par bhi layout na toote —
      // text scale ko safe limit mein rakho.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final scale = media.textScaler.scale(1).clamp(0.9, 1.15);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(scale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
