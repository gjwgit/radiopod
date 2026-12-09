/// KindToggle — the Radio | Podcast toggle atop the Stations screen.
///
// Time-stamp: <Thursday 2026-12-10 09:00:00 +1100 Graham Williams>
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

import 'package:radiopod/utils/station_filter.dart';

/// Which kinds of row the Stations list shows: radio stations, podcasts, or
/// both.
///
/// Each segment turns on and off by itself, and the last one on cannot be
/// turned off, so the list is never emptied by the toggle alone. Both are on
/// to begin with, which is the whole library as before.

class KindToggle extends StatelessWidget {
  final Set<LibraryKind> shown;
  final ValueChanged<Set<LibraryKind>> onChanged;

  const KindToggle({super.key, required this.shown, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return MarkdownTooltip(
      message: '''

      **Radio | Podcast**

      Show your radio stations, your podcasts, or both. Tap either to turn
      it on or off; one is always left on. While only one is shown, a tap
      plays through just those, and the rows cannot be dragged, since the
      hidden ones keep their places in your library.

      ''',
      child: SegmentedButton<LibraryKind>(
        multiSelectionEnabled: true,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: const [
          ButtonSegment(
            value: LibraryKind.radio,
            icon: Icon(Icons.radio),
            label: Text('Radio'),
          ),
          ButtonSegment(
            value: LibraryKind.podcast,
            icon: Icon(Icons.podcasts),
            label: Text('Podcast'),
          ),
        ],
        selected: shown,
        onSelectionChanged: onChanged,
      ),
    );
  }
}
