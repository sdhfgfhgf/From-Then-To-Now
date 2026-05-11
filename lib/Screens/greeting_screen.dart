import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart'; 
import 'package:media_kit/media_kit.dart'; 

import '../global_audio.dart';
import 'slideshow_screen.dart';
import 'birthday_screen.dart'; 

class GreetingScreen extends StatefulWidget {
  const GreetingScreen({super.key});

  @override
  State<GreetingScreen> createState() => _GreetingScreenState();
}

// 🟢 保持 WindowListener 监听器，用来捕捉非代码触发的窗口变化
class _GreetingScreenState extends State<GreetingScreen> with SingleTickerProviderStateMixin, WindowListener {
  bool showOverlayButtons = false;
  
  // 🟢 如果你的应用默认启动就是全屏，可以直接设为 true 作为初始信任状态
  bool isFullScreen = true; 
  
  bool _isTransitioning = false;
  bool _isNavigating = false; 
  
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
    windowManager.addListener(this);

    // 🟢 核心修复 1：延迟 500 毫秒再查状态！等 Windows 底层真正把窗口放大了再问它。
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _checkFullScreen();
    });

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150), 
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );

    _elevationAnimation = Tween<double>(begin: 12.0, end: 2.0).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    windowManager.removeListener(this);
    _pressController.dispose(); 
    super.dispose();
  }

  // 🟢 监听系统底层的全屏事件
  @override
  void onWindowEnterFullScreen() {
    if (mounted) setState(() => isFullScreen = true);
  }

  @override
  void onWindowLeaveFullScreen() {
    if (mounted) setState(() => isFullScreen = false);
  }

  bool _handleKey(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
      if (isFullScreen) {
        _toggleFullScreen();
        return true; // 🟢 告诉系统：这个 ESC 键我处理了，不要再往下传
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
    
    // 🟢 核心修复 2：不管系统有没有发通知，我们自己强制立刻更新 UI 图标！
    if (mounted) {
      setState(() {
        isFullScreen = !isFS;
      });
    }
  }

  Future<void> startShow() async {
    await GlobalAudio.slideshowPlayer.setVolume(0.0);
    await GlobalAudio.slideshowPlayer.open(Media("asset:///assets/22.flac")); 
    await GlobalAudio.slideshowPlayer.seek(Duration.zero);
    await GlobalAudio.slideshowPlayer.setVolume(100.0);

    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 1000),
        pageBuilder: (context, animation, secondaryAnimation) => const SlideshowScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Widget _buildNavMenu() {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.explore_rounded, color: Colors.white, size: 28),
      tooltip: "导航",
      color: const Color(0xFF222222), 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      offset: const Offset(0, 40),
      onSelected: (value) async {
        if (value == 0) return; 
        
        setState(() {
          _isNavigating = true; 
        });

        Widget target = value == 1 ? const SlideshowScreen() : const BirthdayScreen();

        await GlobalAudio.slideshowPlayer.pause(); 

        if (value == 1) {
          await GlobalAudio.slideshowPlayer.setVolume(0.0);
          await GlobalAudio.slideshowPlayer.open(Media("asset:///assets/22.flac"));
          await GlobalAudio.slideshowPlayer.seek(Duration.zero);
          await GlobalAudio.slideshowPlayer.setVolume(100.0);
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
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 0, child: Text("🏠 首页", style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 1, child: Text("📸 时光相簿", style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 2, child: Text("🌌 星空", style: TextStyle(color: Colors.white))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IgnorePointer(
        ignoring: _isNavigating || _isTransitioning,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            setState(() {
              showOverlayButtons = !showOverlayButtons;
            });
          },
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff4a6fa5), Color(0xff2c3e50)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "你的生日小惊喜已送达！请查收 💌",
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black45,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 60),
                      
                      AnimatedOpacity(
                        opacity: _isTransitioning ? 0.0 : 1.0, 
                        duration: const Duration(milliseconds: 400), 
                        curve: Curves.easeOut,
                        child: GestureDetector(
                          onTapDown: (_) {
                            if (_isTransitioning) return;
                            _pressController.forward();
                          },
                          onTapUp: (_) {
                            if (_isTransitioning) return;
                            _pressController.reverse().then((_) {
                              setState(() {
                                _isTransitioning = true;
                              });
                              startShow(); 
                            });
                          },
                          onTapCancel: () {
                            if (_isTransitioning) return;
                            _pressController.reverse();
                          },
                          child: AnimatedBuilder(
                            animation: _pressController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimation.value,
                                child: Material(
                                  elevation: _elevationAnimation.value,
                                  borderRadius: BorderRadius.circular(30),
                                  shadowColor: Colors.black54,
                                  color: Colors.white,
                                  child: child,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 22), 
                              child: const Text(
                                "🎂 22岁我来啦！",
                                style: TextStyle(
                                  fontSize: 26, 
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xff2c3e50),
                                  letterSpacing: 1.0, 
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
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
                          onPressed: () async {
                            await windowManager.close();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}