/// SearchSession — what the Subscribe page was showing, kept for the session.
///
// Time-stamp: <Tuesday 2026-12-15 12:00:00 +1100 Graham Williams>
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

import 'package:radiopod/models/station.dart';
import 'package:radiopod/widgets/now_playing.dart';

/// The Subscribe page's search, kept while the app runs.
///
/// 20261215 gjw The page is disposed whenever another one is chosen, and it
/// took its search with it. A result tapped to audition it played on with
/// nothing anywhere saying what it was: it is in no list, so neither the
/// Stations line nor any row names it. Kept in memory only, never on the
/// device or the Pod, like the search itself.

class SearchSession {
  SearchSession._();

  static String query = '';
  static List<Station> results = const [];
  static bool searched = false;

  /// The result last tapped to audition it.

  static Station? previewed;
}

/// The auditioned station, to pin atop the page while it is still the one on
/// air and the rows below do not already show it. Null otherwise.

Station? pinnedPreview(
  Station? previewed,
  List<Station> shown,
  NowPlaying now,
) {
  if (previewed == null || !now.isCurrent(previewed.id)) return null;
  final active =
      now.playing || now.paused || now.connecting || now.loading || now.failed;
  if (!active) return null;
  if (shown.any((s) => s.id == previewed.id)) return null;

  return previewed;
}
