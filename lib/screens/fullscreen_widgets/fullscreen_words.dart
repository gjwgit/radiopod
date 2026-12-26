/// The fullscreen player's words: the station and what is on.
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

import 'package:material_ui/material_ui.dart';

/// The station's name and what is on, the song fading in as it changes.

class FullscreenWords extends StatelessWidget {
  const FullscreenWords({
    super.key,
    required this.name,
    required this.width,
    this.line,
    this.status,
    this.footer,
    this.textAlign = TextAlign.center,
  });

  final String name;
  final String? line;
  final String? status;
  final Widget? footer;
  final double width;

  /// Centred under the logo; to the start beside the Clock's small logo.

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final align = textAlign == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: align,
        children: [
          Text(
            name,
            textAlign: textAlign,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            layoutBuilder: (current, previous) => Stack(
              alignment: textAlign == TextAlign.center
                  ? Alignment.center
                  : AlignmentDirectional.centerStart,
              children: [...previous, ?current],
            ),
            child: Text(
              status ?? line ?? '',
              key: ValueKey(status ?? line),
              textAlign: textAlign,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 8),
          ?footer,
        ],
      ),
    );
  }
}
