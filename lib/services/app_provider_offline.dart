/// The back catalogue and offline episodes, for the Episodes page.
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

part of 'app_provider.dart';

extension PodcastOffline on AppProvider {
  /// Every episode of a podcast to list, newest first: the kept casts and,
  /// once the feed has been fetched this session, the rest of it.

  List<Cast> episodesOf(String podcastId) =>
      withBackCatalogue(castsOf(podcastId), FeedArchive.of(podcastId));

  /// Whether the whole feed is at hand for [episodesOf].

  bool hasBackCatalogue(String podcastId) => FeedArchive.has(podcastId);

  /// Keep an episode on this device to play offline. An episode already
  /// heard is marked not played first, or the sweep would delete it again
  /// as soon as it arrived. Returns a message when it could not be fetched.

  Future<String?> keepOffline(String podcastId, String guid) async {
    await _adoptCast(podcastId, guid);
    final cast = castsOf(podcastId).where((c) => c.guid == guid).firstOrNull;
    if (cast == null) return 'This episode is no longer in the feed.';
    if (cast.played) await setCastPlayed(podcastId, guid, false);

    return CastDownloads.download(cast.audioUrl);
  }

  /// Delete an episode kept offline, or stop its download.

  Future<void> dropOffline(Cast cast) => CastDownloads.remove(cast.audioUrl);

  /// Bring a back-catalogue episode into the store, so what the listener
  /// does with it is kept and reaches the Pod. Its `updatedAt` is what
  /// keepCasts keeps it by. Nothing to do for a cast already kept.

  Future<void> _adoptCast(String podcastId, String guid) async {
    final stored = castsOf(podcastId);
    if (stored.any((c) => c.guid == guid)) return;
    final cast = FeedArchive.find(podcastId, guid);
    if (cast == null) return;

    await CastStore.put(
      podcastId,
      keepCasts(withBackCatalogue(stored, [cast.withState()])),
    );
    _castsDirty = true;
  }
}
