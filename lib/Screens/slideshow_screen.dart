// ignore_for_file: unnecessary_underscores

import 'dart:async';
import 'dart:io'; 
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:window_manager/window_manager.dart'; 
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../widgets/emoji_rain.dart';
import 'birthday_screen.dart'; 
import 'greeting_screen.dart'; 
import '../global_audio.dart'; 

enum SlideType { photo, video }

class Slide {
  final String asset;
  final SlideType type;
  final double? width;
  final double? height;

  const Slide.photo(this.asset, {this.width, this.height}) : type = SlideType.photo;
  const Slide.video(this.asset, {this.width, this.height}) : type = SlideType.video;
}

class SlideshowScreen extends StatefulWidget {
  const SlideshowScreen({super.key});

  @override
  State<SlideshowScreen> createState() => _SlideshowScreenState();
}

class _SlideshowScreenState extends State<SlideshowScreen>
    with TickerProviderStateMixin {
  
  late final List<Slide> slides = [
    const Slide.photo("assets/Photo1.jpeg"),
    const Slide.photo("assets/Photo2.jpeg"),
    const Slide.photo("assets/Photo3.jpeg"),
    const Slide.photo("assets/Photo4.jpeg"),
    const Slide.photo("assets/Photo5.jpeg"),
    const Slide.photo("assets/Photo6.jpeg"),
    const Slide.photo("assets/Photo7.jpeg"),
    const Slide.photo("assets/Photo8.jpeg"),

    const Slide.video("assets/Video1.mp4", width: 640, height: 360),

    const Slide.photo("assets/Photo9.jpeg"),
    const Slide.photo("assets/Photo10.PNG"),
    const Slide.photo("assets/Photo11.jpeg"),
    const Slide.photo("assets/Photo12.jpeg"),
    const Slide.photo("assets/Photo13.jpeg"),
    const Slide.photo("assets/Photo14.jpeg"),
    const Slide.photo("assets/Photo15.jpeg"),
    const Slide.photo("assets/Photo16.jpeg"),
    const Slide.photo("assets/Photo17.jpeg"),
    const Slide.photo("assets/Photo18.PNG"),
    const Slide.photo("assets/Photo19.PNG"),
    const Slide.photo("assets/Photo20.PNG"),
    const Slide.photo("assets/Photo21.PNG"),
    const Slide.photo("assets/Photo22.PNG"),
    const Slide.photo("assets/Photo23.PNG"),
    const Slide.photo("assets/Photo24.PNG"),
    const Slide.photo("assets/Photo25.PNG"),
    const Slide.photo("assets/Photo26.jpeg"),
    const Slide.photo("assets/Photo27.PNG"),
    const Slide.photo("assets/Photo28.PNG"),
    const Slide.photo("assets/Photo29.PNG"),
    const Slide.photo("assets/Photo30.jpeg"),
    const Slide.photo("assets/Photo31.PNG"),
    const Slide.photo("assets/Photo33.PNG"),
    const Slide.photo("assets/Photo34.PNG"),
    const Slide.photo("assets/Photo35.jpeg"),
    const Slide.photo("assets/Photo36.jpeg"),
    const Slide.photo("assets/Photo37.jpeg"),
    const Slide.photo("assets/Photo38.PNG"),
    const Slide.photo("assets/Photo39.PNG"),
    const Slide.photo("assets/Photo40.PNG"),
    const Slide.photo("assets/Photo41.jpeg"),
    const Slide.photo("assets/Photo42.PNG"),
    const Slide.photo("assets/Photo43.PNG"),
    const Slide.photo("assets/Photo44.jpeg"),
    const Slide.photo("assets/Photo45.PNG"),
    const Slide.photo("assets/Photo46.PNG"),
    const Slide.photo("assets/Photo48.jpeg"),
    const Slide.photo("assets/Photo49.jpeg"),
    const Slide.photo("assets/Photo50.PNG"),
    const Slide.photo("assets/Photo51.jpeg"),
    const Slide.photo("assets/Photo52.jpeg"),
    const Slide.photo("assets/Photo53.jpeg"),
    const Slide.photo("assets/Photo54.jpeg"),
    const Slide.photo("assets/Photo55.jpeg"),
    const Slide.photo("assets/Photo56.jpeg"),
    const Slide.photo("assets/Photo57.jpeg"),
    const Slide.photo("assets/Photo58.jpeg"),
    const Slide.photo("assets/Photo59.jpeg"),
    const Slide.photo("assets/Photo60.jpeg"),
    const Slide.photo("assets/Photo61.jpeg"),
    const Slide.photo("assets/Photo62.jpeg"),
    const Slide.photo("assets/Photo64.PNG"),
    const Slide.photo("assets/Photo65.jpeg"),
    const Slide.photo("assets/Photo66.PNG"),
    const Slide.photo("assets/Photo67.jpeg"),
    const Slide.photo("assets/Photo68.jpeg"),

    const Slide.video("assets/Video2.mp4", width: 240, height: 427),

    const Slide.photo("assets/Photo69.jpeg"),

    const Slide.video("assets/Video3.mp4", width: 240, height: 427),

    const Slide.photo("assets/Photo70.PNG"),
    const Slide.photo("assets/Photo71.jpeg"),
    const Slide.photo("assets/Photo72.jpeg"),
    const Slide.photo("assets/Photo73.jpeg"),
  ];

  final List<List<String>> emojiSets = [
     ["🎈", "🎂", "🧸"], ["🍭", "⭐", "🎉"], ["🌈", "🐥", "🐣"], ["🍦", "🍓", "🎀"],
    ["🎠", "🎡", "🎪"], ["🍰", "🍬", "🍪"], ["🦄", "🐶", "🐱"], ["💖", "✨", "🌟"],
    ["🪕", "🪈", "🎼"], ["🍳", "🥓", "🥘"], ["🐻", "🐼", "🐨"], ["🎵", "🎶", "🎤"],
    ["🍉", "🍒", "🍑"], ["🌙", "⭐", "☁"], ["🎮", "🕹", "👾"], ["📸", "🎞️", "🎬"],
    ["🐟", "🐠", "🐡"], ["💎", "👑", "✨"], ["🍀", "🌿", "🌱"], ["🎀", "🩷", "💗"],
    ["😻", "😽", "🐱"], ["🌺", "🌻", "🌹"], ["🍎", "🍊", "🍋"], ["🎓", "🎏", "🎊"],
    ["🌸", "🌼", "🌷"], ["🍜", "🍣", "🍤"], ["🧃", "🥤", "🍹"], ["⛵", "🌎", "🌊"],
    ["✈️", "🚀", "🛸"], ["🍀", "☀️", "🩵"], ["🍂", "🍁", "🍹"], ["💄", "💍", "💎"],
    ["❣️", "💌", "💗"], ["🎲", "♠️", "♥️"], ["🪄", "🔮", "✨"], ["💐", "💝", "🌹"],
    ["💞", "💟", "💖"], ["📚", "✏️", "📖"], ["🍇", "🍓", "🍍"], ["🖍️", "🎨", "🖌️"],
    ["👑", "💍", "💎"], ["🍡", "🍧", "🍨"], ["🥐", "☕", "🥨"], ["🧁", "🍫", "🍬"],
    ["🐯", "🦁", "🐮"], ["🎂", "🌟", "🎊"], ["🪻", "🌷", "🍃"], ["🌞", "🌤️", "⛅"],
    ["🪐", "🌌", "🌇"], ["🌟", "💫", "✨"], ["🌊", "⛵", "🐚"], ["💝", "💗", "💖"],
    ["💘", "💞", "💓"], ["🩵", "💜", "🩷"], ["🍭", "🍬", "🍡"], ["🎵", "🎶", "💫"],
  ];

  final List<List<Color>> gradients = [
    [const Color(0xff6c8cc7), const Color(0xff1f2f4a)],
    [const Color(0xfff857a6), const Color(0xffff5858)],
    [const Color(0xff43cea2), const Color(0xff185a9d)],
    [const Color(0xffff9966), const Color(0xffff5e62)],
    [const Color(0xffa18cd1), const Color(0xfffbc2eb)],
    [const Color(0xfffad0c4), const Color(0xffff9a9e)],
    [const Color(0xff84fab0), const Color(0xff8fd3f4)],
    [const Color(0xffcfd9df), const Color(0xffe2ebf0)],
    [const Color(0xff667eea), const Color(0xff764ba2)],
    [const Color(0xfff093fb), const Color(0xfff5576c)],
    [const Color(0xff4facfe), const Color(0xff00f2fe)],
    [const Color(0xff30cfd0), const Color(0xff330867)],
    [const Color(0xffffecd2), const Color(0xfffcb69f)],
    [const Color(0xffa1c4fd), const Color(0xffc2e9fb)],
    [const Color(0xffffafbd), const Color(0xffffc3a0)],
    [const Color(0xff2193b0), const Color(0xff6dd5ed)],
    [const Color(0xffcc2b5e), const Color(0xff753a88)],
    [const Color(0xffee9ca7), const Color(0xffffdde1)],
    [const Color(0xff43e97b), const Color(0xff38f9d7)],
    [const Color(0xfffa709a), const Color(0xffffb199)],
    [const Color(0xff30cfd0), const Color(0xff330867)],
    [const Color(0xfff7971e), const Color(0xffffd200)],
    [const Color(0xff56ab2f), const Color(0xffa8e063)],
    [const Color(0xffe53935), const Color(0xffe35d5b)],
    [const Color(0xffc471f5), const Color(0xfffa71cd)],
    [const Color(0xff1f4037), const Color(0xff99f2c8)],
    [const Color(0xff00c6ff), const Color(0xff0072ff)],
    [const Color(0xfff7971e), const Color(0xffffd200)],
    [const Color(0xffff5f6d), const Color(0xffffc371)],
    [const Color(0xff00f260), const Color(0xff0575e6)],
    [const Color(0xffe1eec3), const Color(0xfff05053)],
    [const Color(0xff00b09b), const Color(0xff96c93d)],
    [const Color(0xffff512f), const Color(0xffdd2476)],
    [const Color(0xff1e3c72), const Color(0xff2a5298)],
    [const Color(0xfff12711), const Color(0xffff5f6d)],
    [const Color(0xff667eea), const Color(0xff764ba2)],
    [const Color(0xffff7eb3), const Color(0xffff758c)],
  ];

  int index = 0;
  Timer? timer;

  late AnimationController fadeController;
  late AnimationController zoomController;
  late AnimationController slideController;

  late Animation<double> fadeAnim;
  late Animation<Offset> slideAnim;

  final Random random = Random();
  double rotation = 0;

  double randomRotation() => (random.nextDouble() * 12 - 6) * pi / 180;

  Player? _preloadedPlayer;
  VideoController? _preloadedController; 
  String? _preloadedVideoAsset;
  bool _imagesPrecached = false;

  bool showOverlayButtons = false;
  bool isFullScreen = false;
  bool isPaused = false;
  bool _isMusicFading = false; 
  bool _isExiting = false;

  DateTime _lastInputTime = DateTime.now();

  //   鼠标隐身特性：新增的两个安全变量
  bool _hideCursor = false;
  Timer? _cursorTimer;

  //   鼠标隐身特性：重置定时器的方法
  void _resetCursorTimer() {
    _cursorTimer?.cancel();
    // 3秒钟不碰鼠标，自动进入隐身模式
    _cursorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _hideCursor = true;
        });
      }
    });
  }

  //   鼠标隐身特性：捕捉鼠标移动
  void _onMouseHover(PointerHoverEvent event) {
    if (_hideCursor) {
      setState(() {
        _hideCursor = false; // 鼠标一动，立刻显形
      });
    }
    _resetCursorTimer(); // 重新开始 3 秒倒计时
  }

  @override
  void initState() {
    super.initState();

    _checkFullScreen();
    MediaKit.ensureInitialized();

    rotation = randomRotation();

    fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    zoomController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..forward();

    slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    fadeAnim = CurvedAnimation(
      parent: fadeController,
      curve: Curves.easeInOut,
    );

    slideAnim = Tween<Offset>(
      begin: const Offset(0.1, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: slideController,
        curve: Curves.easeOutCubic,
      ),
    );

    fadeController.forward();
    slideController.forward();

    _startTimerIfPhoto();
    
    //   鼠标隐身特性：启动页面时开始监测
    _resetCursorTimer();
  }

  bool _handleKey(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
      if (isFullScreen) _toggleFullScreen();
      return true;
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

  Future<void> _togglePause() async {
    if (_isMusicFading) return;

    setState(() {
      isPaused = !isPaused;
    });

    if (isPaused) {
      timer?.cancel();
      _isMusicFading = true;
      for (int i = 10; i >= 0; i--) {
        if (!mounted) return;
        await GlobalAudio.slideshowPlayer.setVolume(i * 10.0); //   media_kit 语法
        await Future.delayed(const Duration(milliseconds: 40)); 
      }
      if (isPaused) await GlobalAudio.slideshowPlayer.pause();
      _isMusicFading = false;
    } else {
      _isMusicFading = true;
      await GlobalAudio.slideshowPlayer.setVolume(0.0);
      await GlobalAudio.slideshowPlayer.play();
      for (int i = 1; i <= 10; i++) {
        if (!mounted) return;
        await GlobalAudio.slideshowPlayer.setVolume(i * 10.0); //   media_kit 语法
        await Future.delayed(const Duration(milliseconds: 40));
      }
      if (!mounted) return;
      await GlobalAudio.slideshowPlayer.setVolume(100.0);
      _isMusicFading = false;
      
      _startTimerIfPhoto();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPrecached) {
      for (int i = 0; i < 3 && i < slides.length; i++) {
        if (slides[i].type == SlideType.photo) {
          precacheImage(AssetImage(slides[i].asset), context);
        }
      }
      _imagesPrecached = true;
      _preloadNextSlide(); 
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    _cursorTimer?.cancel(); //   鼠标隐身特性：记得销毁定时器
    fadeController.dispose();
    zoomController.dispose();
    slideController.dispose();
    _preloadedPlayer?.dispose();
    super.dispose();
  }

  void _preloadNextSlide() {
    if (!mounted) return;

    if (index + 1 < slides.length) {
      final nextSlide = slides[index + 1];
      
      if (nextSlide.type == SlideType.video && _preloadedVideoAsset != nextSlide.asset) {
        _preloadedPlayer?.dispose();
        _preloadedPlayer = Player();
        _preloadedController = VideoController(_preloadedPlayer!); 
        
        _preloadedPlayer!.setVolume(0);
        _preloadedPlayer!.open(Media('asset:///${nextSlide.asset}'), play: false);
        _preloadedVideoAsset = nextSlide.asset;
      } else if (nextSlide.type == SlideType.photo) {
        precacheImage(AssetImage(nextSlide.asset), context);
      }
    }
  }

  void _startTimerIfPhoto() {
    timer?.cancel();
    if (isPaused || _isExiting) return; 
    if (slides[index].type == SlideType.photo) {
      timer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => _nextSlide(),
      );
    }
  }

  void _animateTransition() {
    fadeController.forward(from: 0);
    slideController.forward(from: 0);
    zoomController.forward(from: 0);
    rotation = randomRotation();
  }

  void _nextSlide({bool fromUser = false}) {
    if (!mounted) return;
    if (fromUser) timer?.cancel();

    if (index < slides.length - 1) {
      setState(() {
        index++;
        _animateTransition();
      });
      _startTimerIfPhoto();
      _preloadNextSlide();
    } else {
      timer?.cancel();
      if (_isExiting) return;

      setState(() {
        _isExiting = true;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 800),
            pageBuilder: (context, animation, secondaryAnimation) => const BirthdayScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          ),
        );
      });
    }
  }

  void _previousSlide({bool fromUser = false}) {
    if (!mounted) return;
    if (fromUser) timer?.cancel();

    if (index > 0) {
      setState(() {
        index--;
        _animateTransition();
      });
      _startTimerIfPhoto();
      _preloadNextSlide();
    }
  }

  Widget _buildNavMenu() {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.explore_rounded, color: Colors.white, size: 28),
      tooltip: "导航",
      color: const Color(0xFF222222), 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      offset: const Offset(0, 40),
      onSelected: (value) async {
        if (value == 1) return; 
        
        timer?.cancel(); 
        Widget target = value == 0 ? const GreetingScreen() : const BirthdayScreen();

        () async {
          _isMusicFading = true;
          for (int i = 10; i >= 0; i--) {
            if (!mounted) break;
            await GlobalAudio.slideshowPlayer.setVolume(i * 10.0); //   media_kit 语法
            await Future.delayed(const Duration(milliseconds: 40)); 
          }
          await Future.delayed(const Duration(milliseconds: 300));
          await GlobalAudio.slideshowPlayer.pause(); 
          _isMusicFading = false;

          await GlobalAudio.slideshowPlayer.setPlaylistMode(PlaylistMode.none);
        }();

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
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 0, child: Text("🏠 首页", style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 1, child: Text("📸 时光相簿", style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 2, child: Text("🌌 星空", style: TextStyle(color: Colors.white))),
      ],
    );
  }

  Widget _buildSlide() {
    final slide = slides[index];

    if (slide.type == SlideType.photo) {
      return PolaroidPhoto(
        slide.asset,
        customWidth: slide.width,
        customHeight: slide.height,
      );
    } else {
      Player? playerToUse;
      VideoController? controllerToUse; 

      if (_preloadedVideoAsset == slide.asset && _preloadedPlayer != null && _preloadedController != null) {
        playerToUse = _preloadedPlayer;
        controllerToUse = _preloadedController;
        
        _preloadedPlayer = null;
        _preloadedController = null;
        _preloadedVideoAsset = null;
      }

      return PolaroidVideo(
        slide.asset,
        preloadedPlayer: playerToUse, 
        preloadedController: controllerToUse, 
        customWidth: slide.width,
        customHeight: slide.height,
        isPaused: isPaused, 
        onFinished: () => _nextSlide(),
      );
    }
  }

  Widget _buildCaption() {
    if (slides[index].asset == "assets/Photo11.jpeg") {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Text(
          "暗黑风我喜欢！！(❤ ω ❤)",
          style: TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                blurRadius: 10,
                color: Colors.black,
              )
            ],
          ),
        ),
      );
    }
    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = gradients[index % gradients.length];

    return Scaffold(
      //   鼠标隐身特性：用 MouseRegion 包裹最外层，绝不干扰内部动画和视频
      body: MouseRegion(
        cursor: _hideCursor ? SystemMouseCursors.none : SystemMouseCursors.basic,
        onHover: _onMouseHover,
        child: Focus(
          autofocus: true,
          onKeyEvent: (node, event) => _handleKey(event) ? KeyEventResult.handled : KeyEventResult.ignored,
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
              behavior: HitTestBehavior.opaque, 
              onTap: () {
                setState(() {
                  showOverlayButtons = !showOverlayButtons;
                });
              },
              onHorizontalDragEnd: (details) {
                final now = DateTime.now();
                if (now.difference(_lastInputTime).inMilliseconds < 400) return;
                _lastInputTime = now;

                if (details.primaryVelocity == null) return;
                if (details.primaryVelocity! < 0) {
                  _nextSlide(fromUser: true);
                } else if (details.primaryVelocity! > 0) {
                  _previousSlide(fromUser: true);
                }
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: const Duration(seconds: 2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isExiting ? [Colors.black, Colors.black] : gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                  
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: _isExiting ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 1500),
                      child: EmojiRain(
                        emojiSet: _isExiting ? [" "] : emojiSets[index % emojiSets.length],
                        speed: 3,
                      ),
                    ),
                  ),

                  Center(
                    child: AnimatedOpacity(
                      opacity: _isExiting ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 1000),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeTransition(
                            opacity: fadeAnim,
                            child: SlideTransition(
                              position: slideAnim,
                              child: AnimatedBuilder(
                                animation: zoomController,
                                builder: (context, _) {
                                  final scale = 1.0 + zoomController.value * 0.2;
                                  return Transform.rotate(
                                    angle: rotation,
                                    child: Transform.scale(
                                      scale: scale,
                                      child: _buildSlide(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          _buildCaption(),
                        ],
                      ),
                    ),
                  ),
                  
                  if (showOverlayButtons)
                    Positioned(
                      top: 40,
                      right: 20,
                      child: AnimatedOpacity(
                        opacity: _isExiting ? 0.0 : 1.0, 
                        duration: const Duration(milliseconds: 500),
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
                              IconButton(
                                icon: Icon(
                                  isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                tooltip: isPaused ? "继续播放" : "暂停播放",
                                onPressed: _togglePause,
                              ),
                              Container(width: 1, height: 24, color: Colors.white30),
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
                                onPressed: () => exit(0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---- 下面的 PolaroidPhoto 和 PolaroidVideo 完全保持原样，未做任何修改 ----

class PolaroidPhoto extends StatelessWidget {
  final String image;
  final double? customWidth;
  final double? customHeight;
  
  const PolaroidPhoto(this.image, {this.customWidth, this.customHeight, super.key});

  @override
  Widget build(BuildContext context) {
    if (customWidth == null && customHeight == null) {
      return Container(
        width: 320, 
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha:0.4), blurRadius: 20)
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(image, fit: BoxFit.cover),
        ),
      );
    }

    final w = customWidth ?? 300.0;
    final h = customHeight ?? 220.0;
    
    return Container(
      width: w + 24, 
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha:0.4), blurRadius: 20)
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: w,
          height: h,
          child: Image.asset(image, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

class PolaroidVideo extends StatefulWidget {
  final String video;
  final VoidCallback onFinished;
  final Player? preloadedPlayer;
  final VideoController? preloadedController; 
  final double? customWidth;
  final double? customHeight;
  final bool isPaused; 

  const PolaroidVideo(
    this.video, {
    required this.onFinished,
    this.preloadedPlayer,
    this.preloadedController,
    this.customWidth,
    this.customHeight,
    this.isPaused = false, 
    super.key,
  });

  @override
  State<PolaroidVideo> createState() => _PolaroidVideoState();
}

class _PolaroidVideoState extends State<PolaroidVideo> {
  late final Player _player;
  late final VideoController _controller;
  late final StreamSubscription<bool> _completedSub;

  bool _isReady = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();

    _player = widget.preloadedPlayer ?? Player();
    _controller = widget.preloadedController ?? VideoController(_player);
    
    _player.setVolume(0);

    _completedSub = _player.stream.completed.listen((completed) {
      if (completed) {
        widget.onFinished();
      }
    });

    _startVideo();
  }

  @override
  void didUpdateWidget(PolaroidVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPaused != oldWidget.isPaused) {
      if (widget.isPaused) {
        _player.pause();
      } else {
        _player.play();
      }
    }
  }

  Future<void> _startVideo() async {
    try {
      if (_disposed) return;

      if (widget.preloadedPlayer == null) {
        await _player.open(Media('asset:///${widget.video}'), play: false);
      }

      if (_disposed) return;

      if (!widget.isPaused) {
        await _player.play();
      }

      if (!_disposed && mounted) {
        setState(() {
          _isReady = true;
        });
      }
    } catch (e) {
      debugPrint("Video play error: $e");
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _completedSub.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.customWidth ?? 300.0;
    final h = widget.customHeight ?? 220.0;

    return Container(
      width: w + 24,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha:0.4), blurRadius: 20)
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: w,
          height: h,
          child: _isReady || widget.preloadedController != null
              ? IgnorePointer(
                  child: ExcludeFocus(
                    child: Video(
                      controller: _controller,
                      controls: NoVideoControls,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(),
                ),
        ),
      ),
    );
  }
}