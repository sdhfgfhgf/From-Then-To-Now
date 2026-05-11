import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class ConfettiRain extends StatelessWidget {
  final ConfettiController controller;

  const ConfettiRain({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: controller,

        // 🎉 每帧 20% 概率发射（非常密集）
        emissionFrequency: 0.25,

        // 🎉 每次发射 30 个粒子
        numberOfParticles: 30,

        // 🎉 从上往下落
        blastDirectionality: BlastDirectionality.directional,
        blastDirection: pi / 2,

        // 🎉 持续喷射
        shouldLoop: true,

        // 🎉 彩条掉落速度
        gravity: 0.4,

        // 🎉 彩条大小
        minimumSize: const Size(8, 8),
        maximumSize: const Size(16, 16),

        // 🎉 彩条喷射力度
        minBlastForce: 5,
        maxBlastForce: 10,

        // 🎉 彩条颜色
        colors: const [
          Colors.red,
          Colors.blue,
          Colors.green,
          Colors.orange,
          Colors.purple,
          Colors.yellow,
          Colors.pink,
        ],
      ),
    );
  }
}