/// The fullscreen player's controls, shown for a moment after a tap.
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

import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/services/fullscreen_preference.dart';
import 'package:radiopod/services/player.dart';
import 'package:radiopod/utils/fullscreen_style.dart';
import 'package:radiopod/widgets/cast_controls.dart';
import 'package:radiopod/widgets/now_playing_stop_button.dart';

/// Previous, Play or Stop, and Next along the bottom, an episode's seek bar
/// above them while one plays, and Style and Exit in the top corners. Faded
/// in and out whole by the screen, so a control that is not shown takes no
/// taps.

class FullscreenControls extends StatelessWidget {
  const FullscreenControls({
    super.key,
    required this.stations,
    required this.onExit,
    required this.onStyle,
  });

  final Iterable<Station> stations;

  final VoidCallback onExit;

  /// Move to the next style.

  final VoidCallback onStyle;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ValueListenableBuilder<FullscreenStyle>(
                valueListenable: FullscreenPreference.style,
                builder: (context, style, _) => MarkdownTooltip(
                  message:
                      '''

                  **Style: ${style.label}**

                  Change to ${style.next.label}. Settings lists the styles,
                  and the S key does the same.

                  ''',
                  child: IconButton.filledTonal(
                    icon: const Icon(Icons.palette_outlined),
                    onPressed: onStyle,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: MarkdownTooltip(
                message: '''

                **Exit fullscreen**

                Back to the app. Escape or Back does the same.

                ''',
                child: IconButton.filledTonal(
                  icon: const Icon(Icons.fullscreen_exit),
                  onPressed: onExit,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CastControls(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MarkdownTooltip(
                        message: '''

                        **Previous**

                        The station before this one in the list it was
                        started from. Swiping right, or the left arrow key,
                        does the same.

                        ''',
                        child: IconButton(
                          iconSize: 40,
                          icon: const Icon(Icons.skip_previous),
                          onPressed: Player.handler.skipToPrevious,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Transform.scale(
                        scale: 1.4,
                        child: NowPlayingStopButton(stations: stations),
                      ),
                      const SizedBox(width: 24),
                      MarkdownTooltip(
                        message: '''

                        **Next**

                        The station after this one in the list it was
                        started from. Swiping left, or the right arrow key,
                        does the same.

                        ''',
                        child: IconButton(
                          iconSize: 40,
                          icon: const Icon(Icons.skip_next),
                          onPressed: Player.handler.skipToNext,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
