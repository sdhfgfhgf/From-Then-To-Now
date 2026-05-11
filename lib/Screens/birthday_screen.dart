// ignore_for_file: unnecessary_underscores

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'package:media_kit/media_kit.dart'; 
import 'package:screenshot/screenshot.dart';
import 'package:camera/camera.dart'; 
import 'package:window_manager/window_manager.dart'; 

import '../widgets/starfield.dart';
import '../widgets/emoji_rain.dart'; 
import '../global_audio.dart';
import 'slideshow_screen.dart'; 
import 'greeting_screen.dart'; 

class BirthdayScreen extends StatefulWidget {
  const BirthdayScreen({super.key});

  @override
  State<BirthdayScreen> createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen>
    with TickerProviderStateMixin {
  final ConfettiController _confettiController =
      ConfettiController(duration: const Duration(seconds: 5));

  final ScreenshotController screenshotController = ScreenshotController();
  
  CameraController? _cameraController; 

  bool cameraReady = false;
  bool showStart = true;
  bool showBirthdayText = false;
  
  bool showStoryText = false;
  bool showIntroCameraButton = false; 
  bool showCamera = false;
  
  bool hideCameraButton = false; 
  bool countingDown = false;
  int countdown = 3;
  bool flash = false;

  bool showOverlayButtons = false; 
  bool isFullScreen = false; 
  String userEmoji = ""; 
  String _tempEmoji = ""; 
  bool isEmojiRaining = false; 
  bool stopEmojiRainAddition = false; 

  bool showEmojiPicker = false;
  
  bool _isProcessingPhoto = false;
  bool _isNavigating = false;

  double _startOpacity = 1.0; 

  bool _isBlackout = true;

  Uint8List? capturedPhoto;

  late AnimationController starRotationController;
  late AnimationController balloonController;
  late AnimationController birthdayTextController;
  late AnimationController printController;
  late AnimationController hidePhotoController; 
  late AnimationController storyTextController; 
  late AnimationController cameraButtonFadeController; 
  
  late AnimationController breathingController;

  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  late Player confettiPlayer1;
  late Player shutterPlayer;

  late ScrollController _emojiScrollController;

  Timer? _musicTimer;
  Timer? _storyTimer;

  final Map<String, List<String>> _emojiCategories = {
    "💖 爱心心": [
      "❤️", "🧡", "💛", "💚", "💙", "🩵", "💜", "🖤", "🤍", "🤎", "🩷",
      "❣️", "💕", "💞", "💓", "💗", "💖", "💘", "💝", "💟", "🫶", 
      "❤️‍🔥", "💌", "💋"
    ],
    "🥰 小黄脸": [
      "🥰", "😍", "😘", "😚", "😙", "🥳", "🤭", "🤩"
    ],
    "🐱 小猫小狗小恐龙": [
      "🐶", "🐕", "🐾", "🦴", 
      "🐱", "🐈", "🐈‍⬛", "🧶", "😻", "😽", "😸", "😺", 
      "🦖", "🦕"
    ],
    "🌹 鲜花与植物": [
      "🌹","🌺", "🌻", "🌼", "🌷", "🪷", "🌸", "💮", "💐", "🏵️", "🪻", 
      "🍀", "☘️", "🌱", "🌿", "🍃", "🍂", "🍁", "🍄", "🌾", "🌵", "🌴", "🪴", 
      "🌲", "🌳", "🎍", "🎋", "🌰", "🥜", "🫚"
    ],
    "🌌 星空与天气": [
      "☀️", "🌙", "⭐", "🌟", "✨", "🌠", "🌌", "☄️",
      "🌑", "🌒", "🌓", "🌔", "🌕", "🌖", "🌗", "🌘", 
      "🌤️", "⛅", "☁️", "🌦️", "🌧️", "🌨️", "🌩️", "☔", "🌈", "❄️", "⛄", "☃️", "🌫️", "🌊", "💧", "🔥", "⚡"
    ],
    "🎂 庆典与礼物": [
      "🎂", "🎉", "🎊", "🎈", "🎁", "🎀", "🧸", "👑", "💍", "💎", 
      "🪄", "🔮", "🛍️", "🕯️", "🎇", "🎆", "🧧", "🪅", "🪩", "🎐", 
      "🥂", "🍾", "🥳", "💝", "💘", "💌", "🏆", "🏅"
    ],
    "🎶 音乐与旅行": [
      "🎧", "📻", "🎸", "🎹", "🎺", "🎻", "🎵", "🎶", "🎤", "🥁", "🎷",
      "✈️", "🚁", "⛵", "🛳️", "🛥️", "⛺", "🏖️", "🏝️", "🗺️", "🗼", "🗽", "🏰", "🌁", "🏙️", "🌃", "🌉", "🌄", "🌅","🌇", "🌆",
      "🎟️", "🎠", "🎡", "🎢", "🎨", "🎬", "📸", "💡", "🪐", "🛸", "🚀", "🧳", "🛵", "🚲", "🚠"
    ],
    "🛋️ 慵懒与日常": [
      "🛋️", "🛌", "🛁", "🫧", "🪞", "☂️", "🌂", "🪁", "🧶", "🧵", "🧦", "🧤", "🧣",
      "📚", "📖", "🖋️", "📝", "🧩", "⏳", "🕰️", "📮", "📩", "📜",
      "🎮", "🕹️", "📺", "💻", "📱", "☕", "🍵"
    ],
    "🍓 甜蜜与水果": [
      "🍓", "🍒", "🍉", "🍑", "🍎", "🍏", "🍊", "🍋", "🍌", "🍍", 
      "🥭", "🍇", "🍈", "🫐", "🥑", "🥥", "🍅", "🥝", "🍐", "🍋‍🟩"
    ],
    "🍔 零食与大餐": [
      "🍩", "🍰", "🧁", "🍫", "🍬", "🍭", "🍯", "🍮", "🍦", "🍨", "🍧", "🍪", 
      "🥐", "🥞", "🍔", "🍟", "🍕", "🍿", "🌭", "🌮", "🥗", "🥪", "🧇", 
      "🧀", "🍳", "🍞", "🥖", "🥨", "🥯", "🥣",
      "🍝", "🍜", "🍲", "🍛", "🥩", "🍗", "🥘","🥡", "🥚", "🥠", "🥮",
      "🍣", "🍱", "🥟", "🍤", "🍙", "🍚", "🍘", "🍢", "🍡", 
      "🍹", "🍷", "🥂", "🧋", "🍵", "☕", "🧃", "🥛", "🧊", "🍾", "🧉"
    ]
  };

  List<String> _parsedUserEmojis = [];

  @override
  void initState() {
    super.initState();

    _checkFullScreen();
    HardwareKeyboard.instance.addHandler(_handleKey); 
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) _prepareHardwareAndUnveil();
      });
    });
    
    _emojiScrollController = ScrollController();

    confettiPlayer1 = Player();
    shutterPlayer = Player();

    starRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    balloonController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    birthdayTextController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    printController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    hidePhotoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    storyTextController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    cameraButtonFadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150), 
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );
  }

  Future<void> _prepareHardwareAndUnveil() async {
    await initWebcam();
    
    await confettiPlayer1.open(Media("asset:///assets/confetti.mp3"), play: false);
    await shutterPlayer.open(Media("asset:///assets/shutter.mp3"), play: false);

    await Future.delayed(const Duration(milliseconds: 200));

    if (mounted) {
      setState(() {
        _isBlackout = false; 
      });
    }
  }

  bool _handleKey(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
      if (isFullScreen) {
        _toggleFullScreen();
      }
    }
    return false;
  }

  Future<void> _checkFullScreen() async {
    bool isFS = await windowManager.isFullScreen();
    if (mounted) {
      setState(() {
        isFullScreen = isFS;
      });
    }
  }

  Future<void> _toggleFullScreen() async {
    bool isFS = await windowManager.isFullScreen();
    await windowManager.setFullScreen(!isFS);
    if (mounted) {
      setState(() {
        isFullScreen = !isFS;
      });
    }
  }

  Future<void> initWebcam() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        debugPrint("没有找到可用的摄像头");
        return;
      }

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false, 
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          cameraReady = true;
        });
      }
    } catch (e) {
      debugPrint("摄像头初始化失败: $e");
    }
  }

  Future<void> fadeOut22() async {
    for (int i = 10; i >= 0; i--) {
      await GlobalAudio.slideshowPlayer.setVolume(i * 10.0);
      await Future.delayed(const Duration(milliseconds: 40));
    }
    await Future.delayed(const Duration(milliseconds: 300));
    await GlobalAudio.slideshowPlayer.pause();
  }

  void celebrate() async {
    if (_startOpacity < 1.0) return; 

    setState(() {
      _startOpacity = 0.0;
    });

    await fadeOut22();

    if (!mounted) return;

    setState(() {
      showStart = false;
      showBirthdayText = true;
    });

    birthdayTextController.forward();
    balloonController.forward();
    
    await confettiPlayer1.seek(Duration.zero); 
    await confettiPlayer1.play();
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _confettiController.play(); 
      }
    });

    _musicTimer = Timer(const Duration(seconds: 3), () async {
      if (!mounted) return; // 终极安全锁
      await GlobalAudio.slideshowPlayer.setPlaylistMode(PlaylistMode.single);
      await GlobalAudio.slideshowPlayer.setVolume(100.0); 
      await GlobalAudio.slideshowPlayer.open(Media("asset:///assets/SN.flac"));
    });

    _storyTimer = Timer(const Duration(seconds: 7), () async {
      if (!mounted) return;
      
      await birthdayTextController.reverse();
      
      if (!mounted) return;
      setState(() {
        showBirthdayText = false;
        showStoryText = true;
      });
      
      await storyTextController.forward();

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() {
          showIntroCameraButton = true;
        });
        cameraButtonFadeController.forward();
      });
    });
  }

  void openCamera() async {
    storyTextController.reverse();
    await cameraButtonFadeController.reverse();
    
    if (!mounted) return;
    setState(() {
      showStoryText = false;
      showIntroCameraButton = false;
      showCamera = true;
    });
  }

  Future<void> takePhoto() async {
    if (_isProcessingPhoto) return; 

    hidePhotoController.reset();
    
    setState(() {
      _isProcessingPhoto = true; 
      showOverlayButtons = false; 
      if (_parsedUserEmojis.isNotEmpty) {
        isEmojiRaining = true; 
        stopEmojiRainAddition = false; 
      }
      countingDown = true;
    });

    setState(() => countdown = 3);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    
    setState(() => countdown = 2);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    
    setState(() => countdown = 1);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    setState(() {
      countingDown = false;
      hideCameraButton = true;
    });
    
    await Future.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    await shutterPlayer.seek(Duration.zero);
    await shutterPlayer.play();

    final image = await screenshotController.capture();
    
    if (!mounted) return;
    setState(() {
      stopEmojiRainAddition = true; 
      showOverlayButtons = true; 
    });

    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          isEmojiRaining = false;
          stopEmojiRainAddition = false; 
        });
      }
    });

    if (image != null) {
      try {
        final String? userProfile = Platform.environment['USERPROFILE'];
        
        if (userProfile != null) {
          final String directoryPath = '$userProfile\\Pictures\\22nd_Birthday_Memories';
          final Directory dir = Directory(directoryPath);
          
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }

          final now = DateTime.now();
          final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}-${now.minute.toString().padLeft(2, '0')}-${now.second.toString().padLeft(2, '0')}';
          final fileName = '22nd_Birthday_$dateStr.png';
          
          final file = File('${dir.path}\\$fileName');
          await file.writeAsBytes(image);
          
          debugPrint("🎉 照片已成功保存至: ${file.absolute.path}");
        }
      } catch (e) {
        debugPrint("❌ 保存照片失败: $e");
      }
    }

    if (!mounted) return;
    setState(() {
      flash = true;
      hideCameraButton = false; 
    });

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;

    setState(() {
      flash = false;
      capturedPhoto = image;
    });

    await printController.forward(from: 0);

    await Future.delayed(const Duration(seconds: 5));
    if (!mounted) return;

    await hidePhotoController.forward(from: 0);

    if (!mounted) return;
    setState(() {
      capturedPhoto = null;
      printController.reset();
      hidePhotoController.reset();
      _isProcessingPhoto = false; 
    });
  }

  void _openEmojiPicker() {
    setState(() {
      _tempEmoji = userEmoji; 
      showOverlayButtons = false;
      showEmojiPicker = true;
    });
  }

  Future<void> _exitApp() async {
    setState(() {
      _isNavigating = true; 
      _isBlackout = true; 
    });

    // 🟢 核心修复 3：退出应用时，拆除所有定时炸弹
    _musicTimer?.cancel();
    _storyTimer?.cancel();

    final fadeAudio = () async {
      for (int i = 20; i >= 0; i--) {
        await GlobalAudio.slideshowPlayer.setVolume(i * 5.0);
        await Future.delayed(const Duration(milliseconds: 40));
      }
    }();

    await Future.wait([
      fadeAudio,
      Future.delayed(const Duration(milliseconds: 1000))
    ]);

    try {
      if (_cameraController != null) {
        await _cameraController!.dispose();
        _cameraController = null;
      }
      
      await GlobalAudio.slideshowPlayer.pause();
      await confettiPlayer1.pause();
      await shutterPlayer.pause();
    } catch (_) {}

    exit(0);
  }

  Widget _buildNavMenu() {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.explore_rounded, color: Colors.white, size: 28),
      tooltip: "导航",
      color: const Color(0xFF222222), 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      offset: const Offset(0, 40),
      onSelected: (value) async {
        if (value == 2) return; 
        
        setState(() {
          _isNavigating = true; 
          _isBlackout = true; 
        });

        // 🟢 核心修复 4：跳转页面前，拆除所有定时炸弹！防止音乐跑到别的页面去播！
        _musicTimer?.cancel();
        _storyTimer?.cancel();

        Widget target = value == 0 ? const GreetingScreen() : const SlideshowScreen();

        () async {
          final fadeAudio = () async {
            for (int i = 20; i >= 0; i--) {
              await GlobalAudio.slideshowPlayer.setVolume(i * 5.0);
              await Future.delayed(const Duration(milliseconds: 40)); 
            }
          }();
          
          await Future.wait([
            fadeAudio,
            Future.delayed(const Duration(milliseconds: 1000))
          ]);

          if (_cameraController != null) {
            await _cameraController!.dispose(); 
            _cameraController = null; 
          }
          
          await GlobalAudio.slideshowPlayer.pause(); 
          await GlobalAudio.slideshowPlayer.setPlaylistMode(PlaylistMode.none);

          if (value == 1) {
            await GlobalAudio.slideshowPlayer.setVolume(100.0); 
            await GlobalAudio.slideshowPlayer.open(Media("asset:///assets/22.flac"));
          }

          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 800),
              pageBuilder: (context, animation, secondaryAnimation) => target,
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          );
        }();
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 0, child: Text("🏠 首页", style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 1, child: Text("📸 时光相簿", style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 2, child: Text("🌌 星空", style: TextStyle(color: Colors.white))),
      ],
    );
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey); 
    
    // 🟢 核心修复 5：页面销毁时，确保定时炸弹绝对被拆除
    _musicTimer?.cancel();
    _storyTimer?.cancel();
    
    _emojiScrollController.dispose();

    confettiPlayer1.dispose();
    shutterPlayer.dispose();
    _pressController.dispose();
    breathingController.dispose();

    _confettiController.dispose();
    balloonController.dispose();
    birthdayTextController.dispose();
    printController.dispose();
    hidePhotoController.dispose(); 
    storyTextController.dispose();
    cameraButtonFadeController.dispose();

    _cameraController?.dispose(); 
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack( 
        children: [
          IgnorePointer(
            ignoring: _isNavigating,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeIn,
              builder: (context, opacity, child) {
                return Opacity(
                  opacity: opacity,
                  child: child,
                );
              },
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  if (showEmojiPicker) return; 
                  setState(() {
                    showOverlayButtons = !showOverlayButtons;
                  });
                },
                child: Screenshot(
                  controller: screenshotController,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: 1.5,
                        child: const Starfield(),
                      ),

                      AnimatedBuilder(
                        animation: balloonController,
                        builder: (_, __) {
                          final progress = balloonController.value;
                          return Stack(
                            children: List.generate(5, (i) {
                              final x = (i + 0.5) / 5 * screen.width;
                              final y = screen.height + 80 - progress * (screen.height + 160);
                              return Positioned(
                                left: x,
                                top: y,
                                child: Transform.translate(
                                  offset: Offset(sin(progress * 6 + i) * 20, 0),
                                  child: const Text("🎈", style: TextStyle(fontSize: 40)),
                                ),
                              );
                            }),
                          );
                        },
                      ),

                      Align(
                        alignment: Alignment.bottomCenter, 
                        child: ConfettiWidget(
                          confettiController: _confettiController,
                          blastDirectionality: BlastDirectionality.directional,
                          blastDirection: -pi / 2, 
                          emissionFrequency: 0.1, 
                          numberOfParticles: 50,   
                          maxBlastForce: 120,      
                          minBlastForce: 100,       
                          gravity: 0.10,            
                        ),
                      ),
                      
                      if (isEmojiRaining && _parsedUserEmojis.isNotEmpty)
                        Positioned.fill(
                          child: EmojiRain(
                            emojiSet: _parsedUserEmojis,
                            count: 50, 
                            speed: 4,
                            stopRaining: stopEmojiRainAddition, 
                          ),
                        ),

                      if (showStart)
                        Positioned(
                          top: 120,
                          child: AnimatedOpacity(
                            opacity: _startOpacity,
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOut,
                            child: const Text(
                              "岁岁平安顺遂，岁岁有我相伴 💕",
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      if (showStart)
                        Positioned(
                          bottom: 140,
                          child: AnimatedOpacity(
                            opacity: _startOpacity,
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOut,
                            child: GestureDetector(
                              onTapDown: (_) {
                                if (_startOpacity < 1.0) return;
                                _pressController.forward();
                              },
                              onTapUp: (_) {
                                if (_startOpacity < 1.0) return;
                                _pressController.reverse().then((_) => celebrate());
                              },
                              onTapCancel: () {
                                if (_startOpacity < 1.0) return;
                                _pressController.reverse();
                              },
                              child: AnimatedBuilder(
                                animation: Listenable.merge([_pressController, breathingController]),
                                builder: (context, child) {
                                  final scale = _scaleAnimation.value + breathingController.value * 0.08;
                                  final blurRadius = 20.0 + breathingController.value * 20.0;
                                  
                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      width: 140,
                                      height: 140,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [Colors.blue, Colors.indigo],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.blue.withValues(alpha:0.6),
                                            blurRadius: blurRadius,
                                            spreadRadius: 5,
                                          )
                                        ],
                                      ),
                                      child: const Center(
                                        child: Text("🎉", style: TextStyle(fontSize: 60)),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                      if (showBirthdayText)
                        FadeTransition(
                          opacity: birthdayTextController,
                          child: const Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: Text(
                              "Happy 22nd Birthday!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 40,
                                height: 1.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: Colors.black54, blurRadius: 10)
                                ],
                              ),
                            ),
                          ),
                        ),

                      if (showStoryText)
                        Positioned(
                          top: 200, 
                          child: FadeTransition(
                            opacity: storyTextController,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40),
                              child: Text(
                                "那么，22岁的你和21岁的我，\n又将书写出怎样的故事呢？",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 26,
                                  height: 1.6, 
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(color: Colors.black54, blurRadius: 10)
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                      if (showIntroCameraButton)
                        Positioned(
                          bottom: 140,
                          child: FadeTransition(
                            opacity: cameraButtonFadeController,
                            child: GestureDetector(
                              onTapDown: (_) => _pressController.forward(),
                              onTapUp: (_) {
                                _pressController.reverse().then((_) => openCamera());
                              },
                              onTapCancel: () => _pressController.reverse(),
                              child: AnimatedBuilder(
                                animation: Listenable.merge([_pressController, breathingController]),
                                builder: (context, child) {
                                  final scale = _scaleAnimation.value + breathingController.value * 0.08;
                                  final blurRadius = 20.0 + breathingController.value * 25.0;

                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      width: 110,
                                      height: 110,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.blueAccent.withValues(alpha:0.9), 
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.white.withValues(alpha:0.5),
                                            blurRadius: blurRadius,
                                            spreadRadius: 5,
                                          )
                                        ],
                                      ),
                                      child: const Center(
                                        child: Text("📷", style: TextStyle(fontSize: 50)),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 800),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: showCamera
                            ? Column(
                                key: const ValueKey("camera_ui"),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 384,
                                    height: 480, 
                                    padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 100), 
                                    decoration: BoxDecoration(
                                      color: Colors.white, 
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha:0.3),
                                          blurRadius: 15,
                                          offset: const Offset(0, 5),
                                        )
                                      ],
                                    ),
                                    child: Container(
                                      color: Colors.black, 
                                      child: cameraReady && _cameraController != null
                                          ? ClipRect(
                                              child: FittedBox(
                                                fit: BoxFit.cover, 
                                                child: SizedBox(
                                                  width: _cameraController!.value.previewSize?.width ?? 640,
                                                  height: _cameraController!.value.previewSize?.height ?? 480,
                                                  child: CameraPreview(_cameraController!),
                                                ),
                                              ),
                                            )
                                          : const Center(
                                              child: CircularProgressIndicator(color: Colors.white),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  
                                  if (!hideCameraButton)
                                    GestureDetector(
                                      onTap: _isProcessingPhoto ? null : takePhoto, 
                                      child: AnimatedOpacity(
                                        duration: const Duration(milliseconds: 300),
                                        opacity: _isProcessingPhoto ? 0.3 : 1.0, 
                                        child: Container(
                                          width: 70,
                                          height: 70,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white, 
                                          ),
                                          child: Center(
                                            child: Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(color: Colors.black, width: 2),
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                  if (countingDown)
                                    Text(
                                      "$countdown",
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white, 
                                      ),
                                    ),

                                  if (capturedPhoto != null)
                                    AnimatedBuilder(
                                      animation: Listenable.merge([printController, hidePhotoController]),
                                      builder: (_, __) {
                                        final yOffset = 200 * (1 - printController.value) + 600 * hidePhotoController.value;
                                        final opacity = 1.0 - hidePhotoController.value;
                                        
                                        final layoutFactor = max(0.0, printController.value - hidePhotoController.value);
                                        
                                        return Align(
                                          alignment: Alignment.topCenter,
                                          heightFactor: layoutFactor, 
                                          child: Transform.translate(
                                            offset: Offset(0, yOffset),
                                            child: Opacity(
                                              opacity: opacity,
                                              child: Container(
                                                margin: const EdgeInsets.only(top: 20),
                                                width: 260,
                                                padding: const EdgeInsets.all(12),
                                                color: Colors.white,
                                                child: Image.memory(capturedPhoto!),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                ],
                              )
                            : const SizedBox.shrink(), 
                      ),

                      if (flash)
                        Container(
                          color: Colors.white.withValues(alpha:0.9),
                        ),
                        
                      if (showOverlayButtons)
                        Positioned(
                          top: 40,
                          right: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha:0.6), 
                              borderRadius: BorderRadius.circular(20), 
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildNavMenu(),
                                Container(width: 1, height: 24, color: Colors.white30),
                                if (showCamera)...[
                                    IconButton(
                                    icon: Text(
                                      userEmoji.isEmpty ? "✨" : userEmoji, 
                                      style: const TextStyle(fontSize: 24)
                                    ),
                                    tooltip: "设置我们的 Emoji Rain",
                                    onPressed: _openEmojiPicker,
                                  ),
                                  Container(width: 1, height: 24, color: Colors.white30),
                                ],
                                
                                IconButton(
                                  icon: Icon(
                                    isFullScreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  tooltip: isFullScreen ? "退出全屏 (ESC)" : "进入全屏",
                                  onPressed: _toggleFullScreen,
                                ),
                                Container(width: 1, height: 24, color: Colors.white30),
                                IconButton(
                                  icon: const Icon(Icons.exit_to_app_rounded, color: Colors.white, size: 26),
                                  tooltip: "退出应用",
                                  onPressed: _exitApp, 
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (showEmojiPicker)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black87,
                            child: Center(
                              child: Container(
                                width: 420, 
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF222222),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 20)],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text("设置我们的 Emoji Rain", style: TextStyle(color: Colors.white, fontSize: 18)),
                                    const SizedBox(height: 20),
                                    
                                    Container(
                                      height: 60,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        border: Border(bottom: BorderSide(color: Colors.white54)),
                                      ),
                                      child: Text(
                                        _tempEmoji.isEmpty ? "✨ (最多选3个)" : _tempEmoji,
                                        style: TextStyle(
                                          fontSize: _tempEmoji.isEmpty ? 20 : 40, 
                                          color: _tempEmoji.isEmpty ? Colors.white30 : Colors.white
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),

                                    Container(
                                      height: 280, 
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha:0.05),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.white12),
                                      ),
                                      child: RawScrollbar(
                                        controller: _emojiScrollController, 
                                        thumbVisibility: true, 
                                        thumbColor: Colors.white54,
                                        radius: const Radius.circular(20),
                                        thickness: 6,
                                        child: ScrollConfiguration(
                                          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                                          child: CustomScrollView(
                                            controller: _emojiScrollController, 
                                            slivers: _emojiCategories.entries.map((entry) {
                                              return SliverMainAxisGroup(
                                                slivers: [
                                                  SliverToBoxAdapter(
                                                    child: Padding(
                                                      padding: const EdgeInsets.only(top: 16, bottom: 8, left: 16),
                                                      child: Text(
                                                        entry.key, 
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  SliverPadding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                                    sliver: SliverGrid(
                                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                        crossAxisCount: 7, 
                                                        crossAxisSpacing: 8,
                                                        mainAxisSpacing: 12,
                                                      ),
                                                      delegate: SliverChildBuilderDelegate(
                                                        (context, index) {
                                                          final e = entry.value[index];
                                                          return EmojiGridItem(
                                                            emoji: e,
                                                            onTap: () {
                                                              setState(() {
                                                                if (_tempEmoji.characters.length < 3) {
                                                                  _tempEmoji += e;
                                                                }
                                                              });
                                                            },
                                                          );
                                                        },
                                                        childCount: entry.value.length,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 30),
                                    
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              _tempEmoji = ""; 
                                            });
                                          },
                                          child: const Text("清空", style: TextStyle(color: Colors.redAccent, fontSize: 16)),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              showEmojiPicker = false;
                                              showOverlayButtons = true;
                                            });
                                          },
                                          child: const Text("取消", style: TextStyle(color: Colors.white54, fontSize: 16)),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              userEmoji = _tempEmoji; 
                                              _parsedUserEmojis = userEmoji.characters.toList(); 
                                              showEmojiPicker = false;
                                              showOverlayButtons = true; 
                                            });
                                          },
                                          child: const Text("确定", style: TextStyle(color: Colors.blueAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                    ],
                  ),
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_isBlackout, 
              child: AnimatedOpacity(
                opacity: _isBlackout ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                child: Container(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmojiGridItem extends StatefulWidget {
  final String emoji;
  final VoidCallback onTap;

  const EmojiGridItem({super.key, required this.emoji, required this.onTap});

  @override
  State<EmojiGridItem> createState() => _EmojiGridItemState();
}

class _EmojiGridItemState extends State<EmojiGridItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.75 : 1.0, 
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: Center(
          child: Text(widget.emoji, style: const TextStyle(fontSize: 26)),
        ),
      ),
    );
  }
}