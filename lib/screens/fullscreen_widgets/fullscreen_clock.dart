/// The Clock style's face: the time, large, and what is on beneath it.
///
// Time-stamp: <Saturday 2026-12-26 10:00:00 +1100 Graham Williams>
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

/// The time, large and thin, with [logo] and [words] side by side below.
///
/// Rebuilt by the stage on every frame, so the time reads the clock itself
/// and needs no timer of its own. The 12 or 24 hour form follows the
/// device's own setting.

class FullscreenClockFace extends StatelessWidget {
  const FullscreenClockFace({
    super.key,
    required this.logo,
    required this.words,
  });

  /// The logo, small, in its card.

  final Widget logo;

  /// The station and what is on, aligned to the start.

  final Widget words;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.now(),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          maxLines: 1,
          style: TextStyle(
            fontSize: min(size.shortestSide * 0.26, 220),
            fontWeight: FontWeight.w200,
            color: Colors.white.withValues(alpha: 0.85),
            fontFeatures: const [FontFeature.tabularFigures()],
            height: 1,
          ),
        ),
        SizedBox(height: min(size.shortestSide * 0.06, 48)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [logo, const SizedBox(width: 20), words],
        ),
      ],
    );
  }
}
