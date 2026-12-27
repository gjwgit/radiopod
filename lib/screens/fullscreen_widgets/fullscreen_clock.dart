/// The Clock style's face: the time and date, large, and what is on beneath.
///
// Time-stamp: <Sunday 2026-12-27 10:00:00 +1100 Graham Williams>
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

import 'package:radiopod/services/fullscreen_preference.dart';

/// The time, large and thin, to the second unless Settings turns that off;
/// the day and date beneath it, and [logo] and [words] side by side below.
///
/// Rebuilt by the stage on every frame, so the time reads the clock itself
/// and needs no timer of its own. The 12 or 24 hour form follows the
/// device's own setting; the date reads Sunday 27 December 2026.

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
    final local = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final time = clockText(
      now,
      local,
      h24: MediaQuery.alwaysUse24HourFormatOf(context),
      seconds: FullscreenPreference.seconds.value,
    );
    final colour = Colors.white.withValues(alpha: 0.85);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Scaled down rather than wrapped: with the seconds, and AM or PM,
        // the time is too wide for a phone held upright.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: size.width * 0.92),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              maxLines: 1,
              style: TextStyle(
                fontSize: min(size.shortestSide * 0.22, 200),
                fontWeight: FontWeight.w200,
                color: colour,
                fontFeatures: const [FontFeature.tabularFigures()],
                height: 1,
              ),
            ),
          ),
        ),
        SizedBox(height: min(size.shortestSide * 0.02, 16)),
        Text(
          dateText(now),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: min(size.shortestSide * 0.05, 36),
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.7),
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

/// [now] as the clock shows it: 14:05:09, or 2:05:09 PM, and without the
/// seconds unless [seconds].
///
/// MaterialLocalizations formats hours and minutes only, so the seconds are
/// added here, with the hour in the locale's own form.

String clockText(
  DateTime now,
  MaterialLocalizations local, {
  required bool h24,
  bool seconds = true,
}) {
  final tod = TimeOfDay.fromDateTime(now);
  final hour = local.formatHour(tod, alwaysUse24HourFormat: h24);
  final mm = local.formatMinute(tod);
  final ss = seconds ? ':${now.second.toString().padLeft(2, '0')}' : '';
  if (h24) return '$hour:$mm$ss';
  final period = tod.period == DayPeriod.am
      ? local.anteMeridiemAbbreviation
      : local.postMeridiemAbbreviation;

  return '$hour:$mm$ss $period';
}

const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// [now] as the clock's date line: Sunday 27 December 2026.
///
/// Day, month, year, without commas, whatever the device's locale; the app
/// is in English only, so the names are written here rather than taking in
/// intl for them.

String dateText(DateTime now) =>
    '${_days[now.weekday - 1]} ${now.day} ${_months[now.month - 1]} '
    '${now.year}';
