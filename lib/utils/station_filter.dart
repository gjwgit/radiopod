/// Station filter — what the Stations filter box matches.
///
// Time-stamp: <Sunday 2026-10-25 10:00:00 +1100 Graham Williams>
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
import 'package:radiopod/models/station.dart';

/// Whether [station] answers the Stations filter [query], already trimmed
/// and lower-cased. An empty query matches everything.
///
/// 20261025 gjw A podcast matches on more than its name: its description,
/// and the title and show notes of each of its [casts], so a topic finds
/// the podcast that covered it. The notes are the stored summary, the first
/// 400 characters; the full text is fetched only for an episode's Info. A
/// radio station has nothing more to search than its name.

bool stationMatches(Station station, List<Cast> casts, String query) {
  if (query.isEmpty) return true;

  if (_has(station.name, query)) return true;
  if (!station.isPodcast) return false;

  return _has(station.description, query) ||
      casts.any((c) => castMatches(c, query));
}

/// Whether [cast] answers the Episodes filter [query], already trimmed and
/// lower-cased: its title or its stored show notes. An empty query matches
/// everything.

bool castMatches(Cast cast, String query) =>
    query.isEmpty || _has(cast.title, query) || _has(cast.description, query);

/// The stations a playlist called [name] shows for the Playlists filter
/// [query], already trimmed and lower-cased: all of [stations] when the
/// name matches, else those [stationMatches] keeps. Null when the playlist
/// does not match at all and should be hidden.

List<Station>? playlistMatches(
  String name,
  List<Station> stations,
  List<Cast> Function(String stationId) castsOf,
  String query,
) {
  if (query.isEmpty || _has(name, query)) return stations;
  final shown = [
    for (final s in stations)
      if (stationMatches(s, castsOf(s.id), query)) s,
  ];

  return shown.isEmpty ? null : shown;
}

/// The two kinds of row in the library, as the home page's Radio | Podcast
/// toggle names them.

enum LibraryKind {
  radio,
  podcast;

  /// The kind [station] is.

  static LibraryKind of(Station station) => station.isPodcast ? podcast : radio;

  /// The kinds stored as [text], a comma-separated list of names, ignoring
  /// any it does not know. Both kinds when none is left, so a stale or empty
  /// preference never hides the whole library.

  static Set<LibraryKind> parse(String text) {
    final kinds = {
      for (final name in text.split(','))
        for (final k in values)
          if (k.name == name.trim()) k,
    };

    return kinds.isEmpty ? values.toSet() : kinds;
  }

  /// [kinds] as [parse] reads them.

  static String format(Set<LibraryKind> kinds) => [
    for (final k in values)
      if (kinds.contains(k)) k.name,
  ].join(',');
}

/// Whether [station] is of a kind in [shown].

bool kindShown(Station station, Set<LibraryKind> shown) =>
    shown.contains(LibraryKind.of(station));

bool _has(String? text, String query) =>
    text != null && text.toLowerCase().contains(query);
