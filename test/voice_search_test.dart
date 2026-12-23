/// Tests for matching a voice request to a station or playlist.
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

import 'package:flutter_test/flutter_test.dart';

import 'package:radiopod/constants/app.dart';
import 'package:radiopod/models/playlist.dart';
import 'package:radiopod/models/station.dart';
import 'package:radiopod/services/voice_search.dart';

const _stations = [
  Station(
    id: 's1',
    name: 'ABC Classic',
    url: 'https://live.example/c',
    tags: ['classical'],
  ),
  Station(
    id: 's2',
    name: 'ABC Classic 2',
    url: 'https://live.example/c2',
    tags: ['classical'],
  ),
  Station(
    id: 's3',
    name: 'Triple J',
    url: 'https://live.example/j',
    tags: ['Indie', 'rock'],
  ),
  Station(id: 's4', name: 'Radio España', url: 'https://live.example/e'),
  Station(id: 's5', name: 'Jazz Lounge', url: 'https://live.example/z'),
];

const _playlists = [
  Playlist(id: 'p1', name: 'Morning Drive', stationIds: ['s3', 'gone', 's1']),
  Playlist(id: 'p2', name: 'Empty'),
];

VoiceMatch? _match(String query, {Station? current}) =>
    matchVoiceRequest(query, _stations, _playlists, current: current);

void main() {
  test('nothing asked for plays the first station', () {
    final m = _match('');

    expect(m?.station.id, 's1');
    expect(m?.queue, _stations);
    expect(m?.parentId, browseAllStationsId);
  });

  test('just the app name resumes the station on air', () {
    expect(_match('RadioPod', current: _stations[2])?.station.id, 's3');
    expect(_match('play radio pod', current: _stations[2])?.station.id, 's3');
  });

  test('a station by its whole name, whatever the case and punctuation', () {
    expect(_match('triple j')?.station.id, 's3');
    expect(_match('Play ABC Classic 2 on RadioPod')?.station.id, 's2');
    expect(_match('abc classic.')?.station.id, 's1');
  });

  test('a playlist plays from its first station, as its queue', () {
    final m = _match('morning drive');

    expect(m?.station.id, 's3');
    expect(m?.queue.map((s) => s.id), ['s3', 's1']);
    expect(m?.parentId, '${browsePlaylistPrefix}p1');
  });

  test('an empty playlist is not a match', () {
    expect(_match('empty'), isNull);
  });

  test('part of a name finds the closest station', () {
    expect(_match('classic')?.station.id, 's1');
    expect(_match('lounge')?.station.id, 's5');
  });

  test('part of a playlist name finds the playlist', () {
    expect(_match('drive')?.parentId, '${browsePlaylistPrefix}p1');
  });

  test('a tag plays the stations with it', () {
    final m = _match('indie');

    expect(m?.station.id, 's3');
    expect(m?.queue.map((s) => s.id), ['s3']);
  });

  test('more words than a name still find it', () {
    expect(_match('abc classic fm sydney')?.station.id, 's1');
  });

  test('letters beyond English keep their words whole', () {
    expect(_match('radio españa')?.station.id, 's4');
  });

  test('nothing matching is null', () {
    expect(_match('heavy metal madness'), isNull);
  });

  test('no stations at all is null', () {
    expect(matchVoiceRequest('triple j', const [], _playlists), isNull);
  });
}
