/// The toolbar's Fullscreen button.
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

import 'package:material_ui/material_ui.dart';
import 'package:solidui/solidui.dart' show SolidAppBarAction;

import 'package:radiopod/screens/fullscreen_player.dart';

/// Fill the screen with the station on air, as timepod's Fullscreen fills
/// it with the clock.

SolidAppBarAction buildFullscreenAction(BuildContext context) =>
    SolidAppBarAction(
      id: 'fullscreen',
      icon: Icons.fullscreen,
      tooltip: '''

      **Fullscreen**

      Fill the screen with the logo of the station or podcast on air and
      what is playing, and keep the screen awake. Everything drifts slowly
      and the colours turn, so nothing burns into the screen. If nothing
      has been chosen yet, the first station in the list starts.

      Tap for the controls, swipe for the next or previous station, and
      press Escape or Back to come back.

      ''',
      onPressed: () => FullscreenPlayer.open(context),
    );
