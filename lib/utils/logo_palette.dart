/// The colours of a station's logo, for the fullscreen player.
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

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart' show Color, HSVColor;

/// The [count] most telling colours in [rgba], most telling first.
///
/// Pixels are bucketed at four bits a channel and each bucket scored by how
/// many pixels fell in it, weighted towards saturated ones. Transparent
/// pixels, and the near-white and near-black that frame most logos, count
/// for little, so a red logo on white gives red rather than white. A colour
/// too close to one already chosen is passed over. Empty when the image
/// has no colour at all, a black-and-white logo say: the caller then keeps
/// its own.

List<Color> paletteFromPixels(Uint8List rgba, {int count = 3}) {
  final scores = <int, double>{};

  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final key =
        (rgba[i] >> 4) << 8 | (rgba[i + 1] >> 4) << 4 | rgba[i + 2] >> 4;
    final hsv = HSVColor.fromColor(_bucketColour(key));
    if (hsv.value < 0.15 || hsv.saturation < 0.2) continue;
    scores[key] = (scores[key] ?? 0) + 0.25 + hsv.saturation;
  }

  final ranked = scores.keys.toList()
    ..sort((a, b) => scores[b]!.compareTo(scores[a]!));
  final chosen = <Color>[];

  for (final key in ranked) {
    final c = _bucketColour(key);
    if (chosen.every((p) => _distance(p, c) > 0.25)) chosen.add(c);
    if (chosen.length == count) break;
  }

  return chosen;
}

Color _bucketColour(int key) => Color.fromARGB(
  255,
  ((key >> 8) & 0xf) * 17,
  ((key >> 4) & 0xf) * 17,
  (key & 0xf) * 17,
);

double _distance(Color a, Color b) {
  final dr = a.r - b.r;
  final dg = a.g - b.g;
  final db = a.b - b.b;

  return dr * dr + dg * dg + db * db;
}

/// The palette of the image in [bytes], read at a small size, or empty when
/// the bytes are not an image.

Future<List<Color>> paletteFromImageBytes(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData();
    frame.image.dispose();
    codec.dispose();
    if (data == null) return const [];

    return paletteFromPixels(data.buffer.asUint8List());
  } on Object catch (e) {
    debugPrint('[LogoPalette] no palette: $e');

    return const [];
  }
}
