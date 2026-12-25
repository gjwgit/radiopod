/// Podcast episodes kept on the device, to play offline.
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

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'package:radiopod/constants/app.dart';
import 'package:radiopod/models/cast.dart';
import 'package:radiopod/services/cast_store.dart';

/// Episodes downloaded for offline listening, kept until heard.
///
/// 20261226 gjw ON THE DEVICE ONLY, in `episodes/` under the app's support
/// directory, named by a hash of the episode's audio URL. An episode is a
/// copy of the publisher's file, not the listener's data, and tens of
/// megabytes each: nothing of it goes to the Pod.
///
/// ONCE HEARD, GONE. A file whose cast is marked played is deleted at the
/// next [sweep], which follows every change to the casts. That covers an
/// episode finishing here, in the car, or on another device whose progress
/// arrives through the Pod, and the listener marking it played by hand. A
/// file no kept cast names (its podcast deleted, say) goes too.
///
/// Static, like CastStore, because the audio handler plays from here with
/// no screen alive. The web has no files: there [supported] is false and
/// every episode streams.

class CastDownloads {
  CastDownloads._();

  /// Whether this platform can keep episodes.

  static bool get supported => !kIsWeb;

  /// Bumped whenever a download starts, moves on, finishes or is deleted.

  static final changes = ValueNotifier<int>(0);

  static Directory? _dir;
  static Future<bool>? _indexing;
  static final Set<String> _present = {};
  static final Map<String, http.Client> _active = {};
  static final Map<String, double?> _progress = {};
  static StreamSubscription<String>? _watch;
  static Timer? _sweepSoon;

  /// The file name an episode at [url] is kept under.

  static String fileName(String url) =>
      'ep_${sha1.convert(utf8.encode(url))}${_extension(url)}';

  static String _extension(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    final m = RegExp(r'\.([A-Za-z0-9]{2,4})$').firstMatch(path);

    return m == null ? '.audio' : '.${m.group(1)!.toLowerCase()}';
  }

  /// Where the episode at [url] is kept, or null when it is not.

  static String? pathFor(String url) {
    final dir = _dir;
    final name = fileName(url);
    if (dir == null || !_present.contains(name)) return null;

    return '${dir.path}/$name';
  }

  /// What to hand the player for [cast]: the kept file when there is one,
  /// else the publisher's URL.

  static String playableUrl(Cast cast) {
    final path = pathFor(cast.audioUrl);

    return path == null ? cast.audioUrl : Uri.file(path).toString();
  }

  static bool isKept(String url) => pathFor(url) != null;

  static bool isDownloading(String url) => _active.containsKey(url);

  /// How far the download of [url] has got, 0 to 1, or null when the
  /// server gave no length.

  static double? progressOf(String url) => _progress[url];

  /// How many episodes are kept, and their size in bytes.

  static ({int count, int bytes}) get usage {
    final dir = _dir;
    if (dir == null) return (count: 0, bytes: 0);
    var bytes = 0;
    for (final name in _present) {
      try {
        bytes += File('${dir.path}/$name').lengthSync();
      } on Object {
        // Gone from under us: counted at the next index.
      }
    }

    return (count: _present.length, bytes: bytes);
  }

  /// List what is kept, and sweep whenever the casts change. Called once,
  /// from Player.init, after the casts are loaded.

  static Future<void> start() async {
    if (!supported || !await _index()) return;
    _watch ??= CastStore.changes.listen((_) => _scheduleSweep());
    await sweep();
  }

  /// Fetch the episode at [url], replacing nothing already kept. Returns a
  /// message when it could not be fetched, or null.

  static Future<String?> download(String url) async {
    if (!supported || !await _index()) return 'Not available here.';
    if (isKept(url) || isDownloading(url)) return null;

    final client = http.Client();
    _active[url] = client;
    _progress[url] = 0;
    changes.value++;

    final name = fileName(url);
    final part = File('${_dir!.path}/$name.part');
    IOSink? sink;
    try {
      final request = http.Request('GET', Uri.parse(url))
        ..headers['User-Agent'] = userAgent
        ..maxRedirects = 10;
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw HttpException('the server answered ${response.statusCode}');
      }

      final total = response.contentLength;
      var got = 0;
      var shown = 0;
      sink = part.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        got += chunk.length;
        if (total != null && total > 0) {
          final percent = got * 100 ~/ total;
          if (percent != shown) {
            shown = percent;
            _progress[url] = got / total;
            changes.value++;
          }
        } else {
          _progress[url] = null;
        }
      }
      await sink.close();
      sink = null;
      await part.rename('${_dir!.path}/$name');
      _present.add(name);

      return null;
    } on Object catch (e) {
      await sink?.close().catchError((Object _) {});
      if (part.existsSync()) await part.delete().catchError((Object _) => part);
      if (!_active.containsKey(url)) return null; // Cancelled.
      debugPrint('[CastDownloads] $url: $e');

      return 'Could not download the episode. $e';
    } finally {
      _active.remove(url)?.close();
      _progress.remove(url);
      changes.value++;
    }
  }

  /// Stop a download under way.

  static void cancel(String url) {
    _active.remove(url)?.close();
    changes.value++;
  }

  /// Stop or delete the episode at [url].

  static Future<void> remove(String url) async {
    if (isDownloading(url)) return cancel(url);
    await _delete(fileName(url));
    changes.value++;
  }

  /// Delete every kept episode, and stop any download under way.

  static Future<void> removeAll() async {
    for (final url in _active.keys.toList()) {
      cancel(url);
    }
    for (final name in _present.toList()) {
      await _delete(name);
    }
    changes.value++;
  }

  /// Delete what [toSweep] names in the store's casts.

  static Future<void> sweep() async {
    if (_dir == null) return;
    final doomed = toSweep(_present, CastStore.all);
    for (final name in doomed) {
      await _delete(name);
    }
    if (doomed.isNotEmpty) changes.value++;
  }

  static void _scheduleSweep() {
    _sweepSoon?.cancel();
    _sweepSoon = Timer(const Duration(seconds: 2), sweep);
  }

  static Future<void> _delete(String name) async {
    try {
      final f = File('${_dir!.path}/$name');
      if (f.existsSync()) await f.delete();
      _present.remove(name);
    } on Object catch (e) {
      // Windows refuses while the player still holds the file open; the
      // next sweep tries again.
      debugPrint('[CastDownloads] could not delete $name: $e');
    }
  }

  static Future<bool> _index() => _indexing ??= () async {
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory('${base.path}/episodes');
      if (!dir.existsSync()) await dir.create(recursive: true);
      for (final entry in dir.listSync()) {
        final name = entry.uri.pathSegments.last;
        if (name.endsWith('.part')) {
          await File(entry.path).delete().catchError((Object _) => entry);
        } else if (name.startsWith('ep_')) {
          _present.add(name);
        }
      }
      _dir = dir;
      if (_present.isNotEmpty) changes.value++;

      return true;
    } on Object catch (e) {
      debugPrint('[CastDownloads] no episode directory: $e');

      return false;
    }
  }();

  /// Pretend [names] are kept in [dir]. Tests only.

  @visibleForTesting
  static void debugSetKept(String dir, Iterable<String> names) {
    _dir = Directory(dir);
    _indexing = Future.value(true);
    _present
      ..clear()
      ..addAll(names);
  }
}

/// Which of the [present] files to delete: those whose cast is played, and
/// those no cast names at all.
///
/// With no casts at all nothing is deleted as unnamed: the store may simply
/// not be loaded yet, and an empty store must not cost every download.

Set<String> toSweep(Set<String> present, Map<String, List<Cast>> casts) {
  final played = <String>{};
  final named = <String>{};
  for (final list in casts.values) {
    for (final c in list) {
      final name = CastDownloads.fileName(c.audioUrl);
      named.add(name);
      if (c.played) played.add(name);
    }
  }

  return {
    for (final name in present)
      if (played.contains(name) || (named.isNotEmpty && !named.contains(name)))
        name,
  };
}
