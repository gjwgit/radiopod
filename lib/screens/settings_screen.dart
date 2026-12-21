/// SettingsScreen — where your data lives, and the privacy explanation.
///
// Time-stamp: <Wednesday 2026-09-30 09:25:39 +1000 Graham Williams>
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
import 'package:provider/provider.dart';

import 'package:radiopod/screens/settings_widgets/after_cast_section.dart';
import 'package:radiopod/screens/settings_widgets/captions_section.dart';
import 'package:radiopod/screens/settings_widgets/library_storage_section.dart';
import 'package:radiopod/screens/settings_widgets/login_diagnostics_section.dart';
import 'package:radiopod/screens/settings_widgets/sleep_timer_section.dart';
import 'package:radiopod/services/app_provider.dart';
import 'package:radiopod/services/captions/caption_service.dart';
import 'package:radiopod/services/captions/speech_model.dart';

/// Says plainly where RadioPod's data goes, and offers the levers the user
/// has over it.
///
/// A privacy page that only makes claims is worth little, so this one names
/// the exact endpoint that is contacted, what is sent, and what is
/// deliberately not sent. Window size, theme and the security key live in the
/// profile menu that solidui provides, not here.

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<AppProvider>();

    // Made to fill the viewport so the content stays at the top. Something
    // above this screen centres a child that does not fill the height, so
    // when the settings are shorter than the window they were centred
    // vertically. Giving the column a minimum height of the viewport leaves
    // nothing to centre, as on the Import/Export screen.

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight.isFinite
                ? constraints.maxHeight - 48
                : 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Where the library lives ─────────────────────────────────

              const LibraryStorageSection(),

              // ── Privacy ─────────────────────────────────────────────────
              const Gap(32),
              Text('Privacy', style: Theme.of(context).textTheme.titleLarge),
              const Gap(8),
              _paragraph(
                cs,
                '${CaptionService.instance.supported ? 'Apart from the speech models for live captions, described below, ' : ''}'
                'RadioPod contacts two directories, and only when you search '
                'in Subscribe: the community-run Radio-Browser database of stations at '
                'all.api.radio-browser.info, and the open Podcast Index at '
                'api.podcastindex.org. Each is sent your search text and the '
                'name of this app, and nothing else — no WebID, no Pod address, '
                'no library.',
              ),
              const Gap(12),
              _paragraph(
                cs,
                'Sharing a playlist grants the Solid user you name access to '
                'an encrypted copy of that one playlist, and nothing else on '
                "your Pod. A playlist shared with you is read from its owner's "
                'Pod each time your library loads, so their Solid server sees '
                'that request. No one else\'s Pod is contacted until a playlist '
                'has been shared with you.',
              ),
              const Gap(12),
              _paragraph(
                cs,
                'Radio-Browser offers an endpoint for apps to report which '
                'station a listener picked. This data feeds its popularity ranking. '
                'RadioPod does not call it. Nothing about what you listen to '
                'leaves this device.',
              ),
              const Gap(12),
              _paragraph(
                cs,
                "Playing a station connects directly to that station's stream, "
                'so the broadcaster sees a connection from your network, exactly '
                'as it would from any radio player or web browser. A podcast '
                'works the same way: its list of episodes and the episodes '
                'themselves come straight from its publisher. RadioPod adds '
                'nothing to those requests, and never reports which episodes you '
                'have heard; that is kept with your library, on your Pod.',
              ),

              // Captions add two connections, both only at the listener's
              // request, so the claim above has to own up to them.
              if (CaptionService.instance.supported) ...[
                const Gap(12),
                _paragraph(
                  cs,
                  'Live captions, if you switch them on, fetch the speech '
                  'model a station needs once — the English one from '
                  '${englishSpeechModel.host}, the Chinese and English one '
                  'from ${bilingualSpeechModel.host} — and then open a second '
                  'connection to the station for as long as they are on. '
                  'Recognition runs on this device: neither the audio nor the '
                  'words heard are sent anywhere.',
                ),
              ],

              // ── Library size ────────────────────────────────────────────
              const Gap(32),
              Text(
                'Your library',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Gap(8),
              _paragraph(
                cs,
                '${provider.stations.where((s) => !s.isPodcast).length} '
                'stations and '
                '${provider.stations.where((s) => s.isPodcast).length} podcasts '
                'in ${provider.playlists.length} playlists.',
              ),

              // ── Live captions ───────────────────────────────────────────
              const CaptionsSection(),

              // ── Sleep timer ─────────────────────────────────────────────
              const SleepTimerSection(),

              // ── When an episode finishes ────────────────────────────────
              const AfterCastSection(),

              // ── Login diagnostics ───────────────────────────────────────
              //
              // 20260929 gjw Shows itself only when a login has actually been
              // attempted, so it is invisible to anyone who has no trouble.
              const LoginDiagnosticsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paragraph(ColorScheme cs, String text) =>
      Text(text, style: TextStyle(color: cs.onSurfaceVariant));
}
