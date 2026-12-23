/// Tests for a stream address pasted into Subscribe.
///
// Time-stamp: <Wednesday 2026-12-23 10:00:00 +1100 Graham Williams>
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

import 'package:radiopod/utils/stream_url.dart';

void main() {
  group('isPlayableUrl', () {
    test('accepts plain http, which many stations still use', () {
      // example.com rather than a real station: the link checker walks the
      // test files too, and a station address that has since moved fails
      // the build for no reason anyone can act on.

      expect(isPlayableUrl('http://example.com/live/x'), isTrue);
    });

    test('accepts https', () {
      expect(isPlayableUrl('https://example.com/stream'), isTrue);
    });

    test('rejects a bare host with no scheme', () {
      expect(isPlayableUrl('example.com/stream'), isFalse);
    });

    test('rejects a scheme just_audio cannot open', () {
      // rtsp is the plausible mistake — a real streaming scheme that
      // just_audio has no backend for — rather than a local file path,
      // which the link checker would try to resolve on disk.

      expect(isPlayableUrl('ftp://example.com/stream'), isFalse);
      expect(isPlayableUrl('rtsp://example.com/live'), isFalse);
    });

    test('rejects a scheme with no host', () {
      expect(isPlayableUrl('http://'), isFalse);
    });

    test('tolerates surrounding whitespace', () {
      expect(isPlayableUrl('  https://example.com/s  '), isTrue);
    });
  });

  group('stationFromUrl', () {
    test('is named after the host and keeps the address as pasted', () {
      final s = stationFromUrl('  https://example.com/live/stream  ');

      expect(s.name, 'example.com');
      expect(s.url, 'https://example.com/live/stream');
      expect(s.isHls, isFalse);
    });

    test('marks an m3u8 address as HLS', () {
      expect(stationFromUrl('https://example.com/live.M3U8').isHls, isTrue);
    });
  });
}
