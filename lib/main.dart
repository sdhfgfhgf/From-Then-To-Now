import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:window_manager/window_manager.dart'; 

import 'screens/greeting_screen.dart';
import 'screens/slideshow_screen.dart';
import 'screens/birthday_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool isMediaKitReady = false;

  //   终极防线 A (Upgraded): Try, Delay, and Retry
  // Give cold-booting drivers a second chance before giving up.
  try {
    MediaKit.ensureInitialized();
    isMediaKitReady = true;
  } catch (e) {
    debugPrint("MediaKit attempt 1 failed: $e. Waiting 2 seconds for OS drivers...");
    await Future.delayed(const Duration(seconds: 2));
    try {
      MediaKit.ensureInitialized();
      isMediaKitReady = true;
    } catch (e2) {
      debugPrint("MediaKit attempt 2 failed: $e2. Entering Safe Mode.");
    }
  }

  //   终极防线 B
  try {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      title: 'Happy 22nd Birthday!',
      center: true, 
      titleBarStyle: TitleBarStyle.hidden, 
    );

    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await Future.delayed(const Duration(milliseconds: 200)); 
      
      await windowManager.show();
      await windowManager.focus();
      await windowManager.setFullScreen(true); 
    });
  } catch (e) {
    debugPrint("WindowManager exception: $e");
  }

  //   终极防线 C: Pass the initialization state into the app!
  runApp(BirthdayApp(isMediaKitReady: isMediaKitReady));
}

class BirthdayApp extends StatelessWidget {
  final bool isMediaKitReady;
  
  const BirthdayApp({super.key, required this.isMediaKitReady});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Birthday App',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamilyFallback: const [
          'Microsoft YaHei',
          'PingFang SC',
          'Heiti SC',
        ],
      ),
      // If MediaKit failed entirely, route to a safe fallback screen
      // so the app still renders a frame and window_manager can show the window!
      initialRoute: isMediaKitReady ? "/" : "/error",
      routes: {
        "/": (context) => const GreetingScreen(),
        "/slideshow": (context) => const SlideshowScreen(),
        "/birthday": (context) => const BirthdayScreen(),
        "/error": (context) => const MediaKitErrorScreen(), // Create a simple fallback UI!
      },
    );
  }
}

//   Fallback UI: Prevents the app from crashing and creating a zombie process
class MediaKitErrorScreen extends StatelessWidget {
  const MediaKitErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          "Audio/Video drivers are still waking up.\nPlease restart the app.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, color: Colors.white),
        ),
      ),
    );
  }
}