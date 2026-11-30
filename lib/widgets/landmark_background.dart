import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/landmark.dart';

/// Фон страницы здания: картинка assets/backgrounds/<id>.jpg
/// с тёмным градиентом снизу, чтобы текст читался.
/// Если файла нет, показывается размытая аватарка объекта.
class LandmarkBackground extends StatelessWidget {
  const LandmarkBackground(this.landmark, {super.key});

  final Landmark landmark;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          landmark.background,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (context, error, stackTrace) => _BlurredAvatar(landmark),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66101C19), Color(0xCC101C19), Color(0xFF101C19)],
              stops: [0.0, 0.42, 0.78],
            ),
          ),
        ),
      ],
    );
  }
}

class _BlurredAvatar extends StatelessWidget {
  const _BlurredAvatar(this.landmark);

  final Landmark landmark;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: darkBg,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Transform.scale(
          scale: 2.4,
          child: Image.asset(landmark.avatar, fit: BoxFit.cover),
        ),
      ),
    );
  }
}