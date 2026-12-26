/// The moving background of the fullscreen player: colours and rings.
///
// Time-stamp: <Friday 2026-12-25 10:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program. If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams

library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:radiopod/utils/fullscreen_motion.dart';

/// The colours used while a logo has none to give, or before it is read.

const defaultPalette = [
  Color(0xFF6C391D),
  Color(0xFF1D3F6C),
  Color(0xFF4A1D6C),
];

/// Exactly three colours from [palette], made up from its first by turning
/// the hue when the logo gave fewer, so a one-colour logo still has a
/// background that moves.

List<Color> fullPalette(List<Color> palette) {
  if (palette.isEmpty) return defaultPalette;
  final base = HSVColor.fromColor(palette.first);

  return [
    for (var i = 0; i < 3; i++)
      i < palette.length
          ? palette[i]
          : base.withHue((base.hue + 40.0 * i) % 360).toColor(),
  ];
}

/// The background gradient, turned to [turn] radians, its colours darkened
/// so the screen stays mostly dark (kind to OLED, and to a dark room).

Decoration backdropGradient(List<Color> palette, double turn) {
  final dark = [
    for (final c in palette) Color.lerp(c, Colors.black, 0.55)!,
    Colors.black,
  ];
  final begin = Alignment(cos(turn), sin(turn));

  return BoxDecoration(
    gradient: LinearGradient(
      begin: begin,
      end: -begin,
      colors: dark,
      stops: const [0, 0.35, 0.7, 1],
    ),
  );
}

/// Soft pools of the palette's colours wandering over black: the
/// Colour wash style's background.

class WashPainter extends CustomPainter {
  WashPainter({required this.elapsed, required this.palette});

  final Duration elapsed;

  /// Exactly three colours, as [fullPalette] gives.

  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
    final radius = size.longestSide * 0.55;

    for (var i = 0; i < washPools; i++) {
      final at = washPool(elapsed, i);
      final centre =
          size.center(Offset.zero) +
          Offset(at.dx * size.width * 0.35, at.dy * size.height * 0.35);
      final colour = Color.lerp(palette[i], Colors.black, 0.3)!;
      final paint = Paint()
        ..blendMode = BlendMode.screen
        ..shader = RadialGradient(
          colors: [colour.withValues(alpha: 0.8), colour.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: centre, radius: radius));
      canvas.drawCircle(centre, radius, paint);
    }
  }

  @override
  bool shouldRepaint(WashPainter old) =>
      old.elapsed != elapsed || old.palette != palette;
}

/// Radio-wave rings spreading from the logo and fading as they go.

class RingsPainter extends CustomPainter {
  RingsPainter({
    required this.elapsed,
    required this.centre,
    required this.innerRadius,
    required this.colour,
    required this.strength,
  });

  /// Time since the screen opened, which sets where each ring has got to.

  final Duration elapsed;

  /// The logo's centre, drifting with it.

  final Offset centre;

  /// Where a ring starts: just outside the logo.

  final double innerRadius;

  final Color colour;

  /// From 0, no rings, to 1, full rings: eased in and out as playback
  /// starts and stops.

  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;
    final outer = size.longestSide * 0.7;

    for (final phase in ringPhases(elapsed)) {
      final fade = (1 - phase) * (1 - phase);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 + 4 * (1 - phase)
        ..color = colour.withValues(alpha: 0.45 * fade * strength);
      canvas.drawCircle(
        centre,
        innerRadius + (outer - innerRadius) * phase,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(RingsPainter old) =>
      old.elapsed != elapsed ||
      old.centre != centre ||
      old.strength != strength ||
      old.colour != colour;
}
