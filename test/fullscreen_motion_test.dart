/// Tests for the fullscreen player's motion and the logo palette.
///
// Time-stamp: <Friday 2026-12-25 10:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0
///
/// Authors: Graham Williams

library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color, Offset;

import 'package:radiopod/screens/fullscreen_widgets/fullscreen_backdrop.dart';
import 'package:radiopod/utils/fullscreen_motion.dart';
import 'package:radiopod/utils/fullscreen_style.dart';
import 'package:radiopod/utils/logo_palette.dart';

Uint8List _pixels(List<List<int>> rgbas, int each) => Uint8List.fromList([
  for (final p in rgbas)
    for (var i = 0; i < each; i++) ...p,
]);

void main() {
  group('burnInDrift', () {
    test('stays within the radius', () {
      for (var s = 0; s < 4 * 3600; s += 7) {
        final d = burnInDrift(Duration(seconds: s));
        expect(d.dx.abs(), lessThanOrEqualTo(driftRadius + 1e-9));
        expect(d.dy.abs(), lessThanOrEqualTo(driftRadius + 1e-9));
      }
    });

    test('never holds still for a minute', () {
      for (var s = 0; s < 4 * 3600; s += 60) {
        final a = burnInDrift(Duration(seconds: s));
        final b = burnInDrift(Duration(seconds: s + 60));
        expect((a - b).distance, greaterThan(1), reason: 'at $s s');
      }
    });

    test('does not come back to its start within the hour', () {
      final start = burnInDrift(Duration.zero);
      for (var s = 60; s < 3600; s++) {
        final d = burnInDrift(Duration(seconds: s));
        expect(d == start, isFalse, reason: 'at $s s');
      }
      expect(start, isNot(Offset.zero));
    });
  });

  test('the logo breathes only while playing', () {
    const t = Duration(seconds: 1);
    expect(breathScale(t, playing: false), 1);
    expect(breathScale(t, playing: true), closeTo(1.02, 1e-9));
  });

  test('rings are staggered evenly and stay within 0 and 1', () {
    final phases = ringPhases(const Duration(seconds: 2));
    expect(phases, hasLength(ringCount));
    for (final p in phases) {
      expect(p, inInclusiveRange(0, 1));
    }
    expect(phases[1] - phases[0], closeTo(1 / ringCount, 1e-9));
  });

  group('paletteFromPixels', () {
    test('a red logo on white gives red, not white', () {
      final rgba = _pixels([
        [255, 255, 255, 255],
        [220, 20, 20, 255],
      ], 50);
      final p = paletteFromPixels(rgba);
      expect(p, isNotEmpty);
      expect(p.first.r, greaterThan(0.8));
      expect(p.first.g, lessThan(0.2));
    });

    test('ignores transparent pixels and grey', () {
      final rgba = _pixels([
        [20, 20, 220, 0],
        [128, 128, 128, 255],
        [0, 0, 0, 255],
      ], 30);
      expect(paletteFromPixels(rgba), isEmpty);
    });

    test('passes over colours close to one chosen', () {
      final rgba = _pixels([
        [220, 20, 20, 255],
        [210, 30, 30, 255],
        [20, 200, 40, 255],
      ], 20);
      final p = paletteFromPixels(rgba);
      expect(p, hasLength(2));
      expect(p.last.g, greaterThan(0.6));
    });
  });

  group('fullPalette', () {
    test('falls back to the defaults', () {
      expect(fullPalette(const []), defaultPalette);
    });

    test('makes up three from one', () {
      final p = fullPalette(const [Color(0xFFCC2222)]);
      expect(p, hasLength(3));
      expect(p.toSet(), hasLength(3));
    });
  });

  group('washPool', () {
    test('stays on the screen', () {
      for (var s = 0; s < 4 * 3600; s += 7) {
        for (var i = 0; i < washPools; i++) {
          final p = washPool(Duration(seconds: s), i);
          expect(p.dx.abs(), lessThanOrEqualTo(1 + 1e-9));
          expect(p.dy.abs(), lessThanOrEqualTo(1 + 1e-9));
        }
      }
    });

    test('pools start apart', () {
      final at = [for (var i = 0; i < washPools; i++) washPool(.zero, i)];
      expect(at.toSet(), hasLength(washPools));
    });
  });

  group('FullscreenStyle', () {
    test('next visits every style and wraps', () {
      var s = FullscreenStyle.glow;
      final seen = <FullscreenStyle>{};
      for (var i = 0; i < FullscreenStyle.values.length; i++) {
        seen.add(s);
        s = s.next;
      }
      expect(seen, FullscreenStyle.values.toSet());
      expect(s, FullscreenStyle.glow);
    });

    test('an unknown or missing name is Glow', () {
      expect(FullscreenStyle.fromName(null), FullscreenStyle.glow);
      expect(FullscreenStyle.fromName('neon'), FullscreenStyle.glow);
      expect(FullscreenStyle.fromName('clock'), FullscreenStyle.clock);
    });
  });
}
