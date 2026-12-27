/// FullscreenSection — Settings: how the fullscreen player looks.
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

import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'package:radiopod/services/fullscreen_preference.dart';
import 'package:radiopod/utils/fullscreen_style.dart';

/// The fullscreen player's style, one of [FullscreenStyle].
///
/// Follows [FullscreenPreference.style], so a style chosen with the button
/// on the player itself shows here too.

class FullscreenSection extends StatelessWidget {
  const FullscreenSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(32),
        Text('Fullscreen', style: Theme.of(context).textTheme.titleLarge),
        const Gap(8),
        Text(
          'How the fullscreen view looks. In every style everything drifts '
          'slowly and the screen dims after five minutes untouched, so '
          'nothing burns in. The palette button on the fullscreen view, or '
          'the S key, changes style there.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
        ValueListenableBuilder<FullscreenStyle>(
          valueListenable: FullscreenPreference.style,
          builder: (context, style, _) => RadioGroup<FullscreenStyle>(
            groupValue: style,
            onChanged: (choice) {
              if (choice != null) FullscreenPreference.save(choice);
            },
            child: Column(
              children: [
                for (final choice in FullscreenStyle.values)
                  RadioListTile<FullscreenStyle>(
                    contentPadding: EdgeInsets.zero,
                    value: choice,
                    title: Text(choice.label),
                    subtitle: Text(choice.description),
                  ),
              ],
            ),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: FullscreenPreference.seconds,
          builder: (context, on, _) => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: on,
            onChanged: FullscreenPreference.saveSeconds,
            title: const Text('Seconds on the clock'),
            subtitle: const Text(
              'Show the seconds in the Clock style. Turn off for a calmer '
              'clock that changes once a minute.',
            ),
          ),
        ),
      ],
    );
  }
}
