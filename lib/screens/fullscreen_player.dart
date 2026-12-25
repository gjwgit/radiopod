/// The station on air filling the whole screen.
///
// Time-stamp: <Friday 2026-12-25 10:00:00 +1100 Graham Williams>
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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:solidui/solidui.dart' show isDesktop;
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_controls.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_logo.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_stage.dart';
import 'package:radiopod/services/app_provider.dart';
import 'package:radiopod/services/player.dart';
import 'package:radiopod/services/station_logo_cache.dart';
import 'package:radiopod/utils/logo_palette.dart';
import 'package:radiopod/utils/sleep_timer_text.dart';
import 'package:radiopod/widgets/now_playing.dart';

/// The logo of the station on air, large, on colours taken from it, with
/// the song or episode below; the screen kept awake and the window or the
/// system bars out of the way, as timepod's fullscreen clock does.
///
/// A tap shows the controls for a few seconds; a swipe changes station;
/// Escape or Back returns to the app. After a while untouched the whole
/// screen dims, and a tap brings it back.

class FullscreenPlayer extends StatefulWidget {
  const FullscreenPlayer({super.key});

  /// Show the fullscreen player over the app.

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const FullscreenPlayer()));

  @override
  State<FullscreenPlayer> createState() => _FullscreenPlayerState();
}

class _FullscreenPlayerState extends State<FullscreenPlayer> {
  static const _controlsFor = Duration(seconds: 4);
  static const _dimAfter = Duration(minutes: 5);

  bool _controls = true;
  bool _dim = false;
  Timer? _controlsTimer;
  Timer? _dimTimer;

  List<Color> _palette = const [];
  String? _paletteKey;

  @override
  void initState() {
    super.initState();
    _fill(true);
    _wake();
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    _dimTimer?.cancel();
    _fill(false);
    super.dispose();
  }

  // Fill the screen and keep it awake, or put it all back. On a desktop the
  // window goes fullscreen, on a phone the system bars hide.

  void _fill(bool on) {
    unawaited(
      WakelockPlus.toggle(enable: on).catchError((Object e) {
        debugPrint('[FullscreenPlayer] wakelock: $e');
      }),
    );
    SystemChrome.setEnabledSystemUIMode(
      on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
    if (isDesktop && !kIsWeb) unawaited(windowManager.setFullScreen(on));
  }

  /// Show the controls and the full brightness, and start both clocks again.

  void _wake({bool controls = true}) {
    _controlsTimer?.cancel();
    _dimTimer?.cancel();
    setState(() {
      _controls = controls;
      _dim = false;
    });
    if (controls) {
      _controlsTimer = Timer(_controlsFor, () {
        if (mounted) setState(() => _controls = false);
      });
    }
    _dimTimer = Timer(_dimAfter, () {
      if (mounted) setState(() => _dim = true);
    });
  }

  void _exit() => Navigator.of(context).maybePop();

  void _toggle() {
    final playing = Player.handler.playbackState.value.playing;
    unawaited(playing ? Player.handler.stop() : Player.handler.play());
    _wake();
  }

  void _skip(int by) {
    unawaited(
      by > 0 ? Player.handler.skipToNext() : Player.handler.skipToPrevious(),
    );
    _wake();
  }

  // Read the logo's colours when the station or its logo changes. The logo
  // may arrive after the screen opens (StationLogoCache), so the key carries
  // whether it is here yet.

  void _readPalette(Station? station) {
    final key = station == null
        ? null
        : '${station.id}|${station.icon?.length}|'
              '${kIsWeb ? null : StationLogoCache.pathFor(station.favicon)}';
    if (key == _paletteKey) return;
    _paletteKey = key;

    unawaited(
      stationLogoBytes(station).then((bytes) async {
        final palette = bytes == null
            ? const <Color>[]
            : await paletteFromImageBytes(bytes);
        if (mounted && key == _paletteKey) {
          setState(() => _palette = palette);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stations = context.watch<AppProvider>().stations;

    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: _palette.isEmpty ? null : _palette.first,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _exit,
            const SingleActivator(LogicalKeyboardKey.space): _toggle,
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                _skip(-1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                _skip(1),
          },
          child: Focus(
            autofocus: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  _controls && !_dim ? _wake(controls: false) : _wake(),
              onHorizontalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                if (v.abs() > 300) _skip(v < 0 ? 1 : -1);
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: StationLogoCache.changes,
                    builder: (context, _, _) => NowPlayingBuilder(
                      builder: (context, now) => _stage(now, stations),
                    ),
                  ),
                  IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _dim ? 0.55 : 0,
                      duration: const Duration(seconds: 3),
                      child: const ColoredBox(color: Colors.black),
                    ),
                  ),
                  IgnorePointer(
                    ignoring: !_controls,
                    child: AnimatedOpacity(
                      opacity: _controls ? 1 : 0,
                      duration: const Duration(milliseconds: 400),
                      child: FullscreenControls(
                        stations: stations,
                        onExit: _exit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stage(NowPlaying now, List<Station> stations) {
    final station = stations.where((s) => now.isCurrent(s.id)).firstOrNull;
    _readPalette(station);

    final name =
        station?.name ?? Player.handler.mediaItem.value?.title ?? 'RadioPod';

    return FullscreenStage(
      station: station,
      name: name,
      line: now.track,
      status: _status(now),
      playing: now.playing,
      palette: _palette,
      footer: const _SleepLine(),
    );
  }

  String? _status(NowPlaying now) {
    if (now.stationId == null) {
      return 'Nothing on yet. Choose a station or podcast to listen.';
    }
    if (now.failed) return 'Could not connect';
    if (now.connecting) return 'Connecting…';
    if (now.loading) return 'Loading…';
    if (now.paused) return 'Paused';
    if (!now.playing) return 'Stopped';

    return null;
  }
}

/// When the sleep timer will stop playback, while it runs.

class _SleepLine extends StatelessWidget {
  const _SleepLine();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int?>(
    valueListenable: Player.sleepTimer.minutesLeft,
    builder: (context, minutes, _) {
      if (minutes == null) return const SizedBox.shrink();

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, size: 16, color: Colors.white54),
          const SizedBox(width: 6),
          Text(
            'Stops in ${sleepTimerLabel(Duration(minutes: minutes))}',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white54),
          ),
        ],
      );
    },
  );
}
