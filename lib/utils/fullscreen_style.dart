/// The looks the fullscreen player can take.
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

/// How the fullscreen player looks, as chosen in Settings.
///
/// 20261226 gjw EVERY STYLE DRIFTS. The look changes; the burn-in
/// protection (burnInDrift, the dimming after five minutes) does not, so a
/// new style must keep everything bright on the move.

enum FullscreenStyle {
  /// The logo on a blurred copy of itself and its own turning colours, with
  /// rings while playing: the original look.
  glow(
    'Glow',
    'The logo on a blurred copy of itself and its own colours, with '
        'radio waves spreading while it plays.',
  ),

  /// Nothing behind the logo but black, the rings faint.
  black(
    'Black',
    'Just the logo and its words on true black. Kindest to OLED screens '
        'and to a dark room.',
  ),

  /// Soft pools of the logo's colours wandering behind it.
  wash(
    'Colour wash',
    "Soft pools of the logo's colours wander slowly behind it.",
  ),

  /// The time and date, large, with the station and what is on beneath it.
  clock(
    'Clock',
    'The time to the second and the day and date, large, with a small '
        'logo and what is on beneath them. A bedside radio.',
  );

  const FullscreenStyle(this.label, this.description);

  /// The name shown in Settings and on the fullscreen style button.

  final String label;

  /// A sentence saying what the style shows.

  final String description;

  /// The style after this one, wrapping round: what the button on the
  /// fullscreen player moves to.

  FullscreenStyle get next => values[(index + 1) % values.length];

  /// The style stored as [name], or [glow] for one no longer known.

  static FullscreenStyle fromName(String? name) =>
      values.asNameMap()[name] ?? glow;
}
