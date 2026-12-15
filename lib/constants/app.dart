/// RadioPod - app-wide constants.
///
// Time-stamp: <Thursday 2026-10-22 09:23:01 +1100 Graham Williams>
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

import 'package:solidui/solidui.dart' show SolidInviteOthersConfig;

/// Application name displayed in the UI.

const appName = 'RadioPod';

/// Application title displayed as the window title.

const String appTitle = 'RadioPod - Privacy-First Radio and Podcasts';

/// App directory name used by solidpod for storage paths.

const appDirectory = 'radiopod';

/// Pod filename for the saved station library (relative to app directory).

const stationsFileName = 'stations.ttl';

/// Pod filename for the named playlists (relative to app directory).

const playlistsFileName = 'playlists.ttl';

/// Pod filename for every podcast's casts and the listener's progress
/// through them, keyed by the podcast's station id.

const castsFileName = 'casts.ttl';

/// Pod filename for the copy of one playlist that is shared with others,
/// named by the playlist's id so a rename does not break the share.
///
/// The playlist itself lives in [playlistsFileName] with every other one, and
/// holds only station ids. Sharing that file would hand over every playlist,
/// and the ids would mean nothing in the recipient's library, so a playlist is
/// shared as its own file holding the stations themselves.

String sharedPlaylistFileName(String playlistId) =>
    '$sharedPlaylistFilePrefix$playlistId.ttl';

/// How the name of every shared playlist file begins, which is how the
/// recipient tells them apart from anything else in their permission log.

const sharedPlaylistFilePrefix = 'playlist_';

/// Pod filename recording, for each playlist shared WITH the user, the grant
/// it was last taken in from, so one the user has deleted stays deleted
/// until the owner shares it again.

const sharedPlaylistsFileName = 'shared_playlists.ttl';

/// Where RadioPod can be found, for the invitation sent to someone whose Pod
/// has not been set up for RadioPod yet.

const appUrl = 'https://radiopod.solidcommunity.au';

/// The invitation offered when a playlist is shared with someone whose Pod
/// has not been set up for RadioPod: they need to log in once before a
/// playlist can be shared with them.

const inviteOthersConfig = SolidInviteOthersConfig(
  applicationName: appName,
  appUrl: appUrl,
  appDescription:
      'listen to radio and podcasts, with your stations and playlists '
      'stored privately on your own Solid Pod',
  messageTemplate: '''
You might like to try the {appName} app, available online here:

{appUrl}

Signing into {appName} will set up your Pod so that playlists can be shared with you by other Solid users.''',
  subject: 'Try the RadioPod app on your Solid Pod',
  tooltip: '''

  **Invite others**

  Tap to invite someone to try RadioPod. You can copy the invitation to
  the clipboard or share it through any messaging app on your device.

  ''',
);

/// Names the app to every server it asks for something: Radio-Browser,
/// Podcast Index and each podcast's own feed. Radio-Browser's terms of use
/// require it. Bump the version with the app's.

const userAgent = 'RadioPod/2.5.12 (+https://github.com/gjwgit/radiopod)';

/// Notification channel identity for the Android media notification.
///
/// Also the channel Android Auto surfaces the app under, so it must be
/// stable across releases.

const notificationChannelId = 'com.togaware.radiopod.channel.audio';
const notificationChannelName = 'Radio playback';

/// How long the sleep timer runs unless the listener picks otherwise.

const sleepTimerDefault = Duration(minutes: 30);

/// How long the sleep timer spends fading the station out before it stops.
/// Part of the timer's length, not added to it.

const sleepFadeDuration = Duration(seconds: 30);

/// The choices offered when setting a sleep timer.
///
/// Short at the start for "I am nearly asleep already", and long enough at
/// the end to cover an evening. [sleepTimerDefault] must be one of these, so
/// the sheet can show it already selected.

const sleepTimerChoices = <Duration>[
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(minutes: 45),
  Duration(minutes: 60),
  Duration(minutes: 90),
  Duration(minutes: 120),
];

/// The Android applicationId, as set in android/app/build.gradle.kts.
///
/// Needed in Dart to address StationIconProvider, whose authority the
/// manifest builds from `${applicationId}`. Change one and change the other.

const androidApplicationId = 'com.togaware.radiopod';

/// Root of the Android Auto browse tree, and the ids of its two branches.
///
/// Android Auto asks the handler for the children of [browseRootId] and then
/// drills into whichever branch the driver taps. Playlist branches append
/// the playlist id to [browsePlaylistPrefix].

const browseRootId = 'root';
const browseAllStationsId = 'all_stations';
const browsePlaylistPrefix = 'playlist:';

/// How Android Auto should draw a level of the browse tree: one station per
/// row, with its name in full, scrolling.
///
/// The alternative the API offers is 2, a grid of station logo tiles.
/// RadioPod does not use it: most stations have no logo at all, because
/// Radio-Browser's favicon field is empty or dead for a good share of them,
/// so a grid becomes tiles of identical placeholders with the names
/// truncated underneath.

const autoStyleList = 1;

/// SnackBar colours.
///
/// Deliberately understated: a soft pastel BAR carrying near-black text,
/// rather than a saturated theme colour. Tune these to restyle every
/// SnackBar. A negative/orange bar colour goes here when one is first needed.

const snackBarPositive = Color(0xFFC8E6C9); // green.shade100 — bar colour
const snackBarInk = Color(0xFF1B1B1B); // near-black text on a pastel bar

/// How long a SnackBar stays on screen.
///
/// One standard time for every message, matching Flutter's own default.
/// Do NOT extend it for an Undo action — the button rides along for the
/// standard time and then the bar gets out of the way.

const snackBarDuration = Duration(seconds: 4);

/// Surface and text for a SnackBar with no positive or negative sense, e.g.
/// one built directly rather than through app_snack_bar.dart.

const snackBarSurface = Color(0xFF212121); // grey.shade900
const snackBarNeutral = Color(0xFFE0E0E0); // grey.shade300

/// Seed colour for the Material 3 scheme — a warm radio-dial amber.

const seedColour = Color(0xFFB4632A);
