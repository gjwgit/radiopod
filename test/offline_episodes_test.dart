/// Tests for offline episodes and the Episodes page's back catalogue.
///
// Time-stamp: <Saturday 2026-12-26 10:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0
///
/// Authors: Graham Williams

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:radiopod/models/cast.dart';
import 'package:radiopod/screens/podcast_widgets/cast_tile.dart';
import 'package:radiopod/screens/settings_widgets/offline_section.dart';
import 'package:radiopod/services/cast_downloads.dart';
import 'package:radiopod/utils/cast_merge.dart';

Cast _cast(String guid, int n, {bool played = false, DateTime? updatedAt}) =>
    Cast(
      guid: guid,
      title: guid,
      published: DateTime.utc(2020).add(Duration(days: n)),
      audioUrl: 'https://x.example/$guid.mp3',
      played: played,
      updatedAt: updatedAt,
    );

/// [count] casts, newest first, the newest published on day [count].

List<Cast> _feed(int count, {String prefix = 'c'}) => [
  for (var n = count; n > 0; n--) _cast('$prefix$n', n),
];

final _touched = DateTime.utc(2026, 12, 26);

void main() {
  group('keepCasts', () {
    test('keeps the newest twenty untouched casts and no more', () {
      final kept = keepCasts(_feed(50));
      expect(kept, hasLength(maxCastsPerPodcast));
      expect(kept.first.guid, 'c50');
      expect(kept.last.guid, 'c31');
    });

    test('keeps an older cast the listener touched', () {
      final feed = _feed(50);
      feed[40] = feed[40].withState(played: true, at: _touched);
      final kept = keepCasts(feed);
      expect(kept, hasLength(maxCastsPerPodcast + 1));
      expect(kept.last.guid, feed[40].guid);
    });

    test('keeps no more than maxKeptCasts', () {
      final feed = [for (final c in _feed(300)) c.withState(at: _touched)];
      expect(keepCasts(feed), hasLength(maxKeptCasts));
    });

    test('a refresh keeps an adopted old episode', () {
      final feed = _feed(60);
      final adopted = feed[50].withState(at: _touched);
      final stored = keepCasts(
        withBackCatalogue(feed.take(20).toList(), [adopted]),
      );
      final merged = mergeFeed(stored, feed);
      expect(merged.map((c) => c.guid), contains(adopted.guid));
      expect(merged, hasLength(maxCastsPerPodcast + 1));
    });
  });

  group('withBackCatalogue', () {
    test('lists the kept casts, then the rest of the feed, newest first', () {
      final feed = _feed(30);
      final stored = [feed[0].withState(played: true, at: _touched), feed[1]];
      final all = withBackCatalogue(stored, feed);
      expect(all, hasLength(30));
      expect(all.first.played, isTrue, reason: 'the kept copy wins');
      expect(all.last.guid, 'c1');
    });

    test('with no feed fetched it is just the kept casts', () {
      final stored = _feed(5);
      expect(withBackCatalogue(stored, const []), stored);
    });
  });

  group('offline files', () {
    test('are named by the URL, keeping its extension', () {
      final a = CastDownloads.fileName('https://x.example/a.MP3?x=1');
      expect(a, startsWith('ep_'));
      expect(a, endsWith('.mp3'));
      expect(CastDownloads.fileName('https://x.example/a'), endsWith('.audio'));
      expect(a, isNot(CastDownloads.fileName('https://x.example/b.mp3')));
    });

    test('a played episode is swept, one still to hear is kept', () {
      final heard = _cast('heard', 1, played: true);
      final toHear = _cast('tohear', 2);
      final present = {
        CastDownloads.fileName(heard.audioUrl),
        CastDownloads.fileName(toHear.audioUrl),
      };
      expect(
        toSweep(present, {
          'p': [heard, toHear],
        }),
        {CastDownloads.fileName(heard.audioUrl)},
      );
    });

    test('a file no cast names is swept', () {
      final c = _cast('kept', 1);
      const orphan = 'ep_orphan.mp3';
      final present = {CastDownloads.fileName(c.audioUrl), orphan};
      expect(
        toSweep(present, {
          'p': [c],
        }),
        {orphan},
      );
    });

    test('nothing is swept as unnamed before the casts are loaded', () {
      expect(toSweep({'ep_a.mp3'}, const {}), isEmpty);
    });

    test('sizes read in MB, and GB past a thousand', () {
      expect(offlineSize(5500000), '5.5 MB');
      expect(offlineSize(250000000), '250 MB');
      expect(offlineSize(2300000000), '2.3 GB');
    });
  });

  group('the offline button', () {
    Future<void> pump(WidgetTester tester, OfflineState? o, VoidCallback tap) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CastTile(
                cast: _cast('a', 1),
                onTap: () {},
                onEnabled: (_) {},
                onPlayed: (_) {},
                onInfo: () {},
                offline: o,
                onOffline: tap,
              ),
            ),
          ),
        );

    testWidgets('sits under the information button', (tester) async {
      var taps = 0;
      await pump(tester, (
        kept: false,
        downloading: false,
        progress: null,
      ), () => taps++);
      final info = tester.getCenter(find.byIcon(Icons.info_outline));
      final offline = tester.getCenter(
        find.byIcon(Icons.download_for_offline_outlined),
      );
      expect(offline.dy, greaterThan(info.dy));
      expect((offline.dx - info.dx).abs(), lessThan(1));

      await tester.tap(find.byIcon(Icons.download_for_offline_outlined));
      expect(taps, 1);
    });

    testWidgets('shows a kept episode, and a download under way', (
      tester,
    ) async {
      await pump(tester, (
        kept: true,
        downloading: false,
        progress: null,
      ), () {});
      expect(find.byIcon(Icons.offline_pin), findsOneWidget);

      await pump(tester, (
        kept: false,
        downloading: true,
        progress: 0.4,
      ), () {});
      final ring = tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: find.byType(IconButton).last,
          matching: find.byType(CircularProgressIndicator),
        ),
      );
      expect(ring.value, 0.4);
    });

    testWidgets('is left out where episodes cannot be kept', (tester) async {
      await pump(tester, null, () {});
      expect(find.byIcon(Icons.download_for_offline_outlined), findsNothing);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });
  });
}
