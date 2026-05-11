import 'package:media_kit/media_kit.dart'; //   Import media_kit instead of audioplayers

class GlobalAudio {
  //   Change 'AudioPlayer' to 'Player'
  static final Player slideshowPlayer = Player();

  // If you have any other audio players in this file, update them exactly the same way:
  // static final Player backgroundMusicPlayer = Player();
  // static final Player soundEffectsPlayer = Player();

  // It is good practice to have a dispose method here to call when your app completely exits
  static Future<void> disposeAll() async {
    await slideshowPlayer.dispose();
    // await backgroundMusicPlayer.dispose();
  }
}