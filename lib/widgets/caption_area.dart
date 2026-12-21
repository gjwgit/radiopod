/// CaptionArea — makes room for live captions beneath a screen.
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
/// Authors: Tony Chen

library;

import 'package:material_ui/material_ui.dart';

import 'package:radiopod/services/captions/caption_service.dart';
import 'package:radiopod/widgets/caption_panel.dart';

/// Puts the caption panel beneath [child] while captions are on.
///
/// BENEATH, NOT OVER. A floating now-playing bar was tried once and hid the
/// last station in the list; the panel takes its own space instead, and the
/// list simply gets shorter while it is showing. The child keeps its place
/// in the tree either way, so switching captions on does not lose the
/// screen's scroll position.

class CaptionArea extends StatelessWidget {
  final Widget child;

  const CaptionArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final captions = CaptionService.instance;
    if (!captions.supported) return child;

    return ValueListenableBuilder<bool>(
      valueListenable: captions.active,
      builder: (context, on, _) => Column(
        children: [
          Expanded(child: child),
          if (on) const CaptionPanel(),
        ],
      ),
    );
  }
}
