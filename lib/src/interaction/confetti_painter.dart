import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'receipt_confetti_config.dart';

class ConfettiPainter extends CustomPainter {
  ConfettiPainter({
    required this.config,
    required this.animation,
    required this.paperBounds,
    this.tearOffset = 0,
  }) : super(repaint: animation);
  final ReceiptConfettiConfig config;
  final Animation<double> animation;
  final Rect Function() paperBounds;
  final double tearOffset;
  @override
  void paint(Canvas canvas, Size size) {
    if (!config.enabled || animation.value <= 0 || animation.value >= 1) return;
    final bounds = paperBounds();
    final origin =
        switch (config.origin) {
          ReceiptConfettiOrigin.slot => bounds.topCenter,
          ReceiptConfettiOrigin.tearPoint =>
            bounds.topCenter + Offset(0, tearOffset),
          ReceiptConfettiOrigin.center => bounds.center,
          ReceiptConfettiOrigin.custom => config.alignment.withinRect(bounds),
        } +
        config.offset;
    final time = animation.value * config.duration.inMicroseconds / 1000000;
    final random = math.Random(config.seed);
    // ponytail: at most 160 vector particles per burst; no widget or image per particle.
    for (var i = 0; i < config.particleCount; i++) {
      final theta =
          config.direction +
          (random.nextDouble() - .5) * math.pi * 2 * config.spread;
      final speed = config.launchVelocity * (.45 + .55 * random.nextDouble());
      final spin = (random.nextDouble() * 2 - 1) * config.rotation;
      final radius = config.particleSize * (.65 + .7 * random.nextDouble());
      final alpha = config.opacity * (config.fade ? (1 - animation.value) : 1);
      final color = config.colors[i % config.colors.length];
      canvas.save();
      canvas.translate(
        origin.dx + math.cos(theta) * speed * time,
        origin.dy +
            math.sin(theta) * speed * time +
            .5 * config.gravity * time * time,
      );
      canvas.rotate(spin * time);
      final paint = Paint()..color = color.withValues(alpha: color.a * alpha);
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, radius / 2, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius,
            height: radius * .55,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) =>
      config != oldDelegate.config || animation != oldDelegate.animation;
}
