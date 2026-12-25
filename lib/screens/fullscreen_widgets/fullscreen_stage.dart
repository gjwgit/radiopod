/// The fullscreen player's picture: the logo, its words and what moves.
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

import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/scheduler.dart';

import 'package:material_ui/material_ui.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_backdrop.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_logo.dart';
import 'package:radiopod/utils/fullscreen_motion.dart';

/// Everything on the fullscreen player except its controls.
///
/// 20261225 gjw NOTHING STANDS STILL, so nothing burns in. The logo and its
/// words drift together (burnInDrift), the blurred copy behind them drifts
/// the other way, and the background colours turn. Under the system's
/// reduce-motion setting the breath and the rings go, but the drift stays:
/// it is too slow to be seen as motion, and it is what protects the screen.

class FullscreenStage extends StatefulWidget {
  const FullscreenStage({
    super.key,
    required this.station,
    required this.name,
    required this.playing,
    this.line,
    this.status,
    this.footer,
    this.palette = const [],
  });

  /// The station on air, or null when there is none to show.

  final Station? station;

  final String name;

  /// The song on air, or the episode playing.

  final String? line;

  /// Stopped, Paused, Connecting: shown while it is not simply playing.

  final String? status;

  /// Small print below, the sleep timer say.

  final Widget? footer;

  final bool playing;

  /// The logo's colours, most telling first; empty for the defaults.

  final List<Color> palette;

  @override
  State<FullscreenStage> createState() => _FullscreenStageState();
}

class _FullscreenStageState extends State<FullscreenStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _elapsed = ValueNotifier(Duration.zero);

  // The palette fades from the old colours to the new over two seconds.

  List<Color> _from = defaultPalette;
  Duration _changedAt = Duration.zero;

  static const _fade = Duration(seconds: 2);

  // The rings ease in and out over a second as playback starts and stops.

  double _rings = 0;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((t) => _elapsed.value = t)..start();
  }

  @override
  void didUpdateWidget(FullscreenStage old) {
    super.didUpdateWidget(old);
    if (old.palette != widget.palette) {
      _from = _palette(_elapsed.value, old.palette);
      _changedAt = _elapsed.value;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  List<Color> _palette(Duration t, [List<Color>? target]) {
    final to = fullPalette(target ?? widget.palette);
    final k = ((t - _changedAt).inMilliseconds / _fade.inMilliseconds).clamp(
      0.0,
      1.0,
    );

    return [for (var i = 0; i < 3; i++) Color.lerp(_from[i], to[i], k)!];
  }

  double _ringStrength(Duration t, bool on) {
    final step = (t - _lastTick).inMilliseconds / 1000;
    _lastTick = t;
    _rings = (_rings + (on ? step : -step)).clamp(0.0, 1.0);

    return _rings;
  }

  @override
  Widget build(BuildContext context) {
    final calm = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    final logoSize = min(size.shortestSide * 0.45, 320.0);

    final fallback = Center(
      child: Icon(
        widget.station?.isPodcast ?? false ? Icons.podcasts : Icons.radio,
        size: logoSize * 0.5,
        color: Colors.white70,
      ),
    );

    final blurred = RepaintBoundary(
      child: Opacity(
        opacity: 0.35,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
          child: FullscreenLogo(
            station: widget.station,
            fit: BoxFit.cover,
            fallback: const SizedBox.shrink(),
          ),
        ),
      ),
    );

    final card = RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: Colors.black26,
          child: SizedBox.square(
            dimension: logoSize,
            child: FullscreenLogo(
              station: widget.station,
              fit: BoxFit.cover,
              fallback: fallback,
            ),
          ),
        ),
      ),
    );

    final words = _Words(
      name: widget.name,
      line: widget.line,
      status: widget.status,
      footer: widget.footer,
      width: size.width * 0.8,
    );

    return ValueListenableBuilder<Duration>(
      valueListenable: _elapsed,
      builder: (context, t, _) {
        final palette = _palette(t);
        final drift = burnInDrift(t);
        final glow = Color.lerp(palette.first, Colors.white, 0.3)!;
        final breath = calm ? 1.0 : breathScale(t, playing: widget.playing);
        final rings = _ringStrength(t, widget.playing && !calm);

        return DecoratedBox(
          decoration: backdropGradient(palette, backgroundTurn(t)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(
                offset: -drift * 1.5,
                child: Transform.scale(scale: 1.4, child: blurred),
              ),
              CustomPaint(
                painter: RingsPainter(
                  elapsed: t,
                  // The column is the logo, a 0.12 gap and a 0.5 box of
                  // words, so the logo's centre is 0.31 of it above the
                  // screen's.
                  centre: size.center(Offset(0, -logoSize * 0.31)) + drift,
                  innerRadius: logoSize * 0.55,
                  colour: glow,
                  strength: rings,
                ),
              ),
              Transform.translate(
                offset: drift,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: breath,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: glow.withValues(alpha: 0.45),
                                blurRadius: 60,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: card,
                        ),
                      ),
                      SizedBox(height: logoSize * 0.12),
                      SizedBox(height: logoSize * 0.5, child: words),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The station's name and what is on, below the logo.
///
/// The box below the logo is a fixed height, so the logo sits in the same
/// place whatever the words, and the rings stay centred on it.

class _Words extends StatelessWidget {
  const _Words({
    required this.name,
    required this.width,
    this.line,
    this.status,
    this.footer,
  });

  final String name;
  final String? line;
  final String? status;
  final Widget? footer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SizedBox(
      width: width,
      child: Column(
        children: [
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Text(
              status ?? line ?? '',
              key: ValueKey(status ?? line),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 8),
          ?footer,
        ],
      ),
    );
  }
}
