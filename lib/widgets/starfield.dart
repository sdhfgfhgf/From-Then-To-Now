import 'dart:math';
import 'package:flutter/material.dart';

class Starfield extends StatefulWidget {
  const Starfield({super.key});

  @override
  State<Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<Starfield> with TickerProviderStateMixin {
  late List<Star> stars;
  
  // 背景星空旋转与闪烁控制器
  late AnimationController backgroundController;
  
  // 流星控制器
  late AnimationController meteorController;

  bool showMeteor = false;
  Offset meteorStart = Offset.zero;
  double meteorAngle = 0.0;
  final Random random = Random();

  @override
  void initState() {
    super.initState();

    stars = _generateStars(200);

    //  优化：使用 Controller 统一处理背景旋转和闪烁，替代 while 循环
    backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120), // 旋转一圈的时间
    )..repeat();

    //  优化：流星动画，加入缓动曲线使滑动更自然
    meteorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500), // 稍微延长一点时间，让淡入淡出更明显
    );

    _scheduleMeteor();
  }

  // 生成星星（包含随机的初始闪烁相位和大小）
  List<Star> _generateStars(int count) {
    return List.generate(count, (_) {
      return Star(
        position: Offset(random.nextDouble(), random.nextDouble()),
        size: random.nextDouble() * 1.5 + 0.5, // 0.5 到 2.0 之间的大小
        twinklePhase: random.nextDouble() * 2 * pi, // 随机闪烁相位
        twinkleSpeed: random.nextDouble() * 2 + 1, // 随机闪烁速度
      );
    });
  }

  void _scheduleMeteor() {
    // 随机 2 到 6 秒出现一次流星
    Future.delayed(Duration(milliseconds: 2000 + random.nextInt(4000)), () {
      if (mounted) {
        _startMeteor();
        _scheduleMeteor();
      }
    });
  }

  void _startMeteor() {
    setState(() {
      showMeteor = true;
      // 流星起点：稍微偏屏幕上方或左上方，确保能划过屏幕
      meteorStart = Offset(random.nextDouble() * 0.8, random.nextDouble() * 0.2);
      // 角度：向右下倾斜，大约 30 到 60 度
      meteorAngle = pi / 4 + (random.nextDouble() - 0.5) * pi / 6;
    });

    meteorController.forward(from: 0).then((_) {
      if (mounted) {
        setState(() {
          showMeteor = false;
        });
      }
    });
  }

  @override
  void dispose() {
    backgroundController.dispose();
    meteorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF020617), Color(0xFF0A0F2C)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      //  优化：使用 AnimatedBuilder 只在动画更新时重绘 CustomPaint，提高性能
      child: AnimatedBuilder(
        animation: Listenable.merge([backgroundController, meteorController]),
        builder: (context, _) {
          return CustomPaint(
            painter: StarPainter(
              stars: stars,
              showMeteor: showMeteor,
              meteorStart: meteorStart,
              meteorAngle: meteorAngle,
              meteorProgress: meteorController.value,
              backgroundTime: backgroundController.value * 2 * pi, // 用于旋转和闪烁计算
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

// 定义星星数据结构
class Star {
  final Offset position;
  final double size;
  final double twinklePhase;
  final double twinkleSpeed;

  Star({
    required this.position,
    required this.size,
    required this.twinklePhase,
    required this.twinkleSpeed,
  });
}

class StarPainter extends CustomPainter {
  final List<Star> stars;
  final bool showMeteor;
  final Offset meteorStart;
  final double meteorAngle;
  final double meteorProgress;
  final double backgroundTime;

  StarPainter({
    required this.stars,
    required this.showMeteor,
    required this.meteorStart,
    required this.meteorAngle,
    required this.meteorProgress,
    required this.backgroundTime,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. 绘制旋转闪烁星空
    canvas.save();
    // 将坐标系移到中心进行旋转
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(backgroundTime); // 使用动画时间作为旋转角度
    canvas.translate(-size.width / 2, -size.height / 2);

    final starPaint = Paint();

    for (final star in stars) {
      //  优化：计算星星的闪烁透明度 (正弦波呼吸效果)
      final opacity = (sin(backgroundTime * 60 * star.twinkleSpeed + star.twinklePhase) + 1) / 2 * 0.7 + 0.3; // 透明度在 0.3 到 1.0 之间跳动
      
      starPaint.color = Colors.white.withValues(alpha:opacity);
      
      canvas.drawCircle(
        Offset(star.position.dx * size.width, star.position.dy * size.height),
        star.size,
        starPaint,
      );
    }
    canvas.restore();

    // 2. 绘制流星
    if (showMeteor && meteorProgress > 0 && meteorProgress < 1) {
      //  优化：流星淡入淡出逻辑
      // 前 20% 时间淡入，后 20% 时间淡出，中间保持全亮
      double meteorOpacity = 1.0;
      if (meteorProgress < 0.2) {
        meteorOpacity = meteorProgress * 5; // 0 -> 1
      } else if (meteorProgress > 0.8) {
        meteorOpacity = (1 - meteorProgress) * 5; // 1 -> 0
      }

      // 为了让流星划得更远，乘以一个大于 1 的系数
      final distance = meteorProgress * size.width * 1.5; 

      // 动态计算流星尾巴长度（速度快时尾巴拉长，速度慢时变短，并结合透明度）
      final currentMeteorLength = 150.0 * (sin(meteorProgress * pi));

      final head = Offset(
        meteorStart.dx * size.width + cos(meteorAngle) * distance,
        meteorStart.dy * size.height + sin(meteorAngle) * distance,
      );

      final tail = Offset(
        head.dx - cos(meteorAngle) * currentMeteorLength,
        head.dy - sin(meteorAngle) * currentMeteorLength,
      );

      //  优化：绘制流星头部光晕 (发光效果)
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha:meteorOpacity * 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
      canvas.drawCircle(head, 4.0, glowPaint);

      //  优化：绘制流星本体，头部更粗更亮，尾部更细更暗
      final meteorPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha:meteorOpacity * 0.6),
            Colors.white.withValues(alpha:meteorOpacity), 
          ],
          stops: const [0.0, 0.7, 1.0], // 渐变集中在尾部，头部保持高亮
        ).createShader(Rect.fromPoints(tail, head))
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(tail, head, meteorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant StarPainter oldDelegate) {
    // 因为涉及连续动画，始终重绘
    return true; 
  }
}