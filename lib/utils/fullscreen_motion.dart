/// How the fullscreen player moves, as pure functions of elapsed time.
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
import 'dart:ui' show Offset;

/// Seconds for one sweep across, and one sweep down.
///
/// 20261225 gjw Two periods with no common factor trace a Lissajous figure
/// that does not close for hours (173 x 131 seconds), so the logo and its
/// words never settle into a worn path. timepod steps its clock by the
/// golden angle each minute instead; a radio screen is watched less closely
/// than a clock, so here the drift is continuous and slow enough not to be
/// seen as movement.

const _driftXSeconds = 173.0;
const _driftYSeconds = 131.0;

/// How far the logo and its words wander from the centre, at most.

const driftRadius = 36.0;

/// The burn-in shift after [elapsed], within [radius] of the centre on
/// each axis.

Offset burnInDrift(Duration elapsed, {double radius = driftRadius}) {
  final s = elapsed.inMilliseconds / 1000;

  return Offset(
        sin(2 * pi * s / _driftXSeconds),
        sin(2 * pi * s / _driftYSeconds + pi / 4),
      ) *
      radius;
}

/// Seconds for one slow breath of the logo, in and out.

const _breathSeconds = 4.0;

/// The logo's scale after [elapsed]: a two percent swell while playing,
/// exactly one otherwise.

double breathScale(Duration elapsed, {required bool playing}) {
  if (!playing) return 1;
  final s = elapsed.inMilliseconds / 1000;

  return 1 + 0.02 * sin(2 * pi * s / _breathSeconds);
}

/// Seconds for a ring to travel from the logo's edge to the screen's.

const ringSeconds = 6.0;

/// How many rings are spreading at once.

const ringCount = 3;

/// How far out each ring is after [elapsed], from 0 at the logo's edge to
/// 1 at its widest, evenly staggered so one leaves as another fades.

List<double> ringPhases(Duration elapsed) {
  final s = elapsed.inMilliseconds / 1000;

  return [
    for (var i = 0; i < ringCount; i++) ((s / ringSeconds) + i / ringCount) % 1,
  ];
}

/// The angle, in radians, the background colours have turned to after
/// [elapsed]: once round every two minutes, so no part of the screen holds
/// one colour for long.

double backgroundTurn(Duration elapsed) =>
    2 * pi * (elapsed.inMilliseconds / 1000 / 120 % 1);

/// Seconds for each pool of colour in the wash to cross, and to rise:
/// all different and with no common factor, so the pools never line up
/// the same way twice.

const _washXSeconds = [97.0, 113.0, 151.0];
const _washYSeconds = [89.0, 127.0, 139.0];

/// How many pools of colour the wash has.

const washPools = 3;

/// Where pool [i] of the colour wash is after [elapsed], each axis from -1
/// to 1 across the screen.

Offset washPool(Duration elapsed, int i) {
  final s = elapsed.inMilliseconds / 1000;
  final phase = 2 * pi * i / washPools;

  return Offset(
    sin(2 * pi * s / _washXSeconds[i] + phase),
    cos(2 * pi * s / _washYSeconds[i] + phase),
  );
}
