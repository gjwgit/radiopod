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
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_clock.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_logo.dart';
import 'package:radiopod/screens/fullscreen_widgets/fullscreen_words.dart';
import 'package:radiopod/utils/fullscreen_motion.dart';
import 'package:radiopod/utils/fullscreen_style.dart';

/// Everything on the fullscreen player except its controls.
///
/// 20261225 gjw NOTHING STANDS STILL, so nothing burns in. The logo and its
/// words drift together (burnInDrift), the blurred copy behind them drifts
/// the other way, and the background colours turn. Under the system's
/// reduce-motion setting the breath and the rings go, but the drift stays:
/// it is too slow to be seen as motion, and it is what protects the screen.
///
/// 20261226 gjw Four styles (FullscreenStyle) share that drift. Clock has
/// no rings or breath: a bedside clock should be still to the eye.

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
    this.style = FullscreenStyle.glow,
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

  /// How it looks, as chosen in Settings.

  final FullscreenStyle style;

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
    final style = widget.style;
    final calm = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    final clock = style == FullscreenStyle.clock;
    final logoSize = clock
        ? min(size.shortestSide * 0.18, 112.0)
        : min(size.shortestSide * 0.45, 320.0);
    final radius = clock ? 16.0 : 24.0;

    // Room under the logo for the name, two lines of song and the sleep
    // line: half the logo, but never less, or a phone's smaller logo
    // leaves too little and a long title overflows.

    final gap = logoSize * 0.12;
    final wordsHeight = max(logoSize * 0.5, 132.0);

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
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: style == FullscreenStyle.black
              ? Colors.white10
              : Colors.black26,
          child: SizedBox.square(
            dimension: logoSize,
            child: FullscreenLogo(
              station: widget.station,
              fit: BoxFit.cover,
              fallback: Center(
                child: Icon(
                  widget.station?.isPodcast ?? false
                      ? Icons.podcasts
                      : Icons.radio,
                  size: logoSize * 0.5,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final words = FullscreenWords(
      name: widget.name,
      line: widget.line,
      status: widget.status,
      footer: widget.footer,
      width: clock ? min(size.width * 0.55, 520) : size.width * 0.8,
      textAlign: clock ? TextAlign.start : TextAlign.center,
    );

    return ValueListenableBuilder<Duration>(
      valueListenable: _elapsed,
      builder: (context, t, _) {
        final palette = _palette(t);
        final drift = burnInDrift(t);
        final glow = Color.lerp(palette.first, Colors.white, 0.3)!;
        final breath = calm || clock
            ? 1.0
            : breathScale(t, playing: widget.playing);
        final rings = _ringStrength(t, widget.playing && !calm && !clock);

        final logo = Transform.scale(
          scale: breath,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: glow.withValues(
                    alpha: style == FullscreenStyle.black ? 0.2 : 0.45,
                  ),
                  blurRadius: clock ? 24 : 60,
                  spreadRadius: clock ? 1 : 4,
                ),
              ],
            ),
            child: card,
          ),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            ..._background(style, t, palette, drift, blurred),
            if (!clock)
              CustomPaint(
                painter: RingsPainter(
                  elapsed: t,
                  // The column is the logo, a gap and the box of words,
                  // centred, so the logo's centre is half of the gap and
                  // the box above the screen's.
                  centre:
                      size.center(Offset(0, -(gap + wordsHeight) / 2)) + drift,
                  innerRadius: logoSize * 0.55,
                  colour: glow,
                  strength: style == FullscreenStyle.black
                      ? rings * 0.5
                      : rings,
                ),
              ),
            Transform.translate(
              offset: drift,
              child: Center(
                child: clock
                    ? FullscreenClockFace(logo: logo, words: words)
                    // The box below the logo is a fixed height, so the
                    // logo sits in the same place whatever the words, and
                    // the rings stay centred on it.
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          logo,
                          SizedBox(height: gap),
                          SizedBox(height: wordsHeight, child: words),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  // What lies behind the logo: the turning gradient for Glow (with the
  // blurred logo drifting the other way) and Clock, the wandering pools for
  // Colour wash, and nothing at all for Black.

  List<Widget> _background(
    FullscreenStyle style,
    Duration t,
    List<Color> palette,
    Offset drift,
    Widget blurred,
  ) => switch (style) {
    FullscreenStyle.black => const [ColoredBox(color: Colors.black)],
    FullscreenStyle.wash => [
      CustomPaint(
        painter: WashPainter(elapsed: t, palette: palette),
      ),
    ],
    FullscreenStyle.clock => [
      DecoratedBox(decoration: backdropGradient(palette, backgroundTurn(t))),
      const ColoredBox(color: Colors.black38),
    ],
    FullscreenStyle.glow => [
      DecoratedBox(decoration: backdropGradient(palette, backgroundTurn(t))),
      Transform.translate(
        offset: -drift * 1.5,
        child: Transform.scale(scale: 1.4, child: blurred),
      ),
    ],
  };
}
