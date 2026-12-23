/// Voice search — what "play ... on RadioPod" asks for.
///
// Time-stamp: <Wednesday 2026-12-23 12:00:00 +1100 Graham Williams>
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

import 'package:radiopod/constants/app.dart';
import 'package:radiopod/models/playlist.dart';
import 'package:radiopod/models/station.dart';

/// What to play for a voice request: the [station], the [queue] Next and
/// Previous move through, and the browse folder [parentId] that queue is
/// reported as, just as though the driver had tapped the station there.

typedef VoiceMatch = ({Station station, List<Station> queue, String parentId});

/// Match the words of a voice request, "play ABC Classic on RadioPod", to
/// the library, or null when nothing in it matches.
///
/// 20261223 gjw Android Auto and the Assistant hand over only the words
/// spoken, with the app's own name usually but not always taken off. They
/// are matched, most exact first, against:
///
/// 1. nothing at all ("play RadioPod"): the station on air, [current], or
///    else the first of the stations, in the user's own order;
/// 2. a station's name, then a playlist's;
/// 3. a station's name, then a playlist's, holding every word asked for,
///    the shortest such name winning, as the closest;
/// 4. a tag, such as "jazz", playing the stations with it;
/// 5. a station's name all of whose words were asked for, as "ABC Classic
///    FM Sydney" for "ABC Classic", the longest such name winning.
///
/// A station is queued with all the stations, as in All Stations; a
/// playlist plays from its first station with the playlist as the queue.

VoiceMatch? matchVoiceRequest(
  String query,
  List<Station> stations,
  List<Playlist> playlists, {
  Station? current,
}) {
  if (stations.isEmpty) return null;

  final asked = _words(_stripRequest(query));

  VoiceMatch byStation(Station s) =>
      (station: s, queue: stations, parentId: browseAllStationsId);

  if (asked.isEmpty) return byStation(current ?? stations.first);

  final byId = {for (final s in stations) s.id: s};

  VoiceMatch? byPlaylist(Playlist p) {
    final queue = [
      for (final id in p.stationIds)
        if (byId[id] != null) byId[id]!,
    ];
    if (queue.isEmpty) return null;

    return (
      station: queue.first,
      queue: queue,
      parentId: '$browsePlaylistPrefix${p.id}',
    );
  }

  final said = asked.join(' ');

  // 2. The whole name.

  for (final s in stations) {
    if (_words(s.name).join(' ') == said) return byStation(s);
  }
  for (final p in playlists) {
    if (_words(p.name).join(' ') == said) {
      final m = byPlaylist(p);
      if (m != null) return m;
    }
  }

  // 3. A name holding every word asked for, the shortest first.

  final holding = [
    for (final s in stations)
      if (_holdsAll(_words(s.name), asked)) s,
  ]..sort((a, b) => a.name.length.compareTo(b.name.length));
  if (holding.isNotEmpty) return byStation(holding.first);

  final holdingLists = [
    for (final p in playlists)
      if (_holdsAll(_words(p.name), asked)) p,
  ]..sort((a, b) => a.name.length.compareTo(b.name.length));
  for (final p in holdingLists) {
    final m = byPlaylist(p);
    if (m != null) return m;
  }

  // 4. A tag.

  final tagged = [
    for (final s in stations)
      if (s.tags.any((t) => _words(t).join(' ') == said)) s,
  ];
  if (tagged.isNotEmpty) {
    return (
      station: tagged.first,
      queue: tagged,
      parentId: browseAllStationsId,
    );
  }

  // 5. A name all of whose words were asked for, the longest first.

  final within = [
    for (final s in stations)
      if (_words(s.name).isNotEmpty && _holdsAll(asked, _words(s.name))) s,
  ]..sort((a, b) => b.name.length.compareTo(a.name.length));
  if (within.isNotEmpty) return byStation(within.first);

  return null;
}

/// The request without "play" before it or "on RadioPod" after it, which
/// can be left on the words handed over.

String _stripRequest(String query) {
  var q = ' ${_words(query).join(' ')} ';
  q = q.replaceFirst(RegExp(r'^ play '), ' ');
  q = q.replaceFirst(RegExp(r' (on |in |with |using )?radio ?pod $'), ' ');

  return q.trim();
}

/// Lower case words, without punctuation. Letters of any language count,
/// so a name such as "Radio España" keeps its words whole.

List<String> _words(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim()
    .split(' ')
    .where((w) => w.isNotEmpty)
    .toList();

/// Whether [have] holds every one of [want].

bool _holdsAll(List<String> have, List<String> want) {
  final set = have.toSet();

  return want.every(set.contains);
}
