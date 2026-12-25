/// Every episode each podcast's feed listed when last fetched.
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

import 'package:radiopod/models/cast.dart';

/// The back catalogue the Episodes page scrolls on into.
///
/// 20261226 gjw The store keeps only the newest casts and those the
/// listener has touched (keepCasts), because it is written to the Pod
/// whole. The rest of a feed is kept here, in memory only, from the last
/// fetch: feeds are fetched after every load, so it is filled soon after
/// the app starts, and the page fetches the feed itself if it is not.
/// Nothing here is the listener's: it is the publisher's list, as fetched.

class FeedArchive {
  FeedArchive._();

  static final Map<String, List<Cast>> _feeds = {};

  /// The feed's casts for [podcastId], newest first, or empty.

  static List<Cast> of(String podcastId) => _feeds[podcastId] ?? const [];

  /// Whether the feed for [podcastId] has been fetched this session.

  static bool has(String podcastId) => _feeds.containsKey(podcastId);

  /// Keep the feed's [casts] for [podcastId].

  static void put(String podcastId, List<Cast> casts) =>
      _feeds[podcastId] = [...casts]
        ..sort((a, b) => b.published.compareTo(a.published));

  /// The feed's copy of one cast, or null.

  static Cast? find(String podcastId, String guid) =>
      of(podcastId).where((c) => c.guid == guid).firstOrNull;
}
