import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class EmojiRain extends StatefulWidget {
  final List<String> emojiSet;
  final int count;
  final double speed;
  //  1. 新增：接收外部的停雨指令
  final bool stopRaining; 

  const EmojiRain({
    super.key,
    required this.emojiSet,
    this.count = 60,
    this.speed = 3,
    this.stopRaining = false, // 默认不停止
  });

  @override
  State<EmojiRain> createState() => _EmojiRainState();
}

class _EmojiRainState extends State<EmojiRain>
    with SingleTickerProviderStateMixin {
  late Ticker ticker;
  final Random random = Random();

  late List<_FallingEmoji> emojis;

  @override
  void initState() {
    super.initState();

    _generateEmojis();

    ticker = createTicker(_tick)..start();
  }

  void _generateEmojis() {
    emojis = List.generate(widget.count, (_) {
      return _FallingEmoji(
        emoji: widget.emojiSet[random.nextInt(widget.emojiSet.length)],
        x: random.nextDouble(),
        y: -(random.nextDouble() * 1.5 + 0.2), 
        size: random.nextDouble() * 28 + 18,
        speed: random.nextDouble() * 0.4 + 0.6, 
      );
    });
  }

  void _tick(Duration elapsed) {
    setState(() {
      for (var e in emojis) {
        e.y += 0.002 * widget.speed * e.speed; // 每帧下落一点

        //  2. 核心修改：到底部后，如果要“停雨”，就不再把它重置回顶部！
        if (e.y > 1.2) {
          if (!widget.stopRaining) {
            e.y = -0.2; // 只有没收到停雨指令时，才循环下落
          }
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant EmojiRain oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.emojiSet != widget.emojiSet) {
      for (var e in emojis) {
        e.emoji = widget.emojiSet[random.nextInt(widget.emojiSet.length)];
      }
    }
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: emojis.map((e) {
            return Positioned(
              left: e.x * constraints.maxWidth,
              top: e.y * constraints.maxHeight,
              child: Text(
                e.emoji,
                style: TextStyle(fontSize: e.size),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _FallingEmoji {
  String emoji;
  final double x;
  double y;
  final double size;
  final double speed;

  _FallingEmoji({
    required this.emoji,
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
  });
}