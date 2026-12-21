/// Tests for pinning an auditioned search result atop the Subscribe page.
///
// Time-stamp: <Tuesday 2026-12-15 12:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3
//
/// Authors: Graham Williams

library;

import 'package:flutter_test/flutter_test.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/screens/search_widgets/search_session.dart';
import 'package:radiopod/widgets/now_playing.dart';

const _brisbane = Station(
  id: 'rb-brisbane',
  name: 'ABC Radio Brisbane',
  url: 'https://x.example/brisbane',
);
const _other = Station(
  id: 'rb-other',
  name: 'Other',
  url: 'https://x.example/other',
);

void main() {
  test('pinned while it plays and the results do not show it', () {
    const now = NowPlaying(stationId: 'rb-brisbane', playing: true);

    expect(pinnedPreview(_brisbane, const [], now), _brisbane);
    expect(pinnedPreview(_brisbane, const [_other], now), _brisbane);
  });

  test('pinned while connecting, paused or failed, so it can be stopped', () {
    for (final now in const [
      NowPlaying(stationId: 'rb-brisbane', connecting: true),
      NowPlaying(stationId: 'rb-brisbane', paused: true),
      NowPlaying(stationId: 'rb-brisbane', failed: true),
    ]) {
      expect(pinnedPreview(_brisbane, const [], now), _brisbane);
    }
  });

  test('not pinned when the results already list it', () {
    const now = NowPlaying(stationId: 'rb-brisbane', playing: true);

    expect(pinnedPreview(_brisbane, const [_other, _brisbane], now), isNull);
  });

  test('not pinned once stopped, or once another station is on', () {
    expect(
      pinnedPreview(
        _brisbane,
        const [],
        const NowPlaying(stationId: 'rb-brisbane'),
      ),
      isNull,
    );
    expect(
      pinnedPreview(
        _brisbane,
        const [],
        const NowPlaying(stationId: 'rb-other', playing: true),
      ),
      isNull,
    );
  });

  test('nothing auditioned, nothing pinned', () {
    const now = NowPlaying(stationId: 'rb-brisbane', playing: true);

    expect(pinnedPreview(null, const [], now), isNull);
  });
}
