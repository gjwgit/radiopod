/// A station's logo drawn large, and the bytes behind it.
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

import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/services/station_logo_cache.dart';
import 'package:radiopod/utils/station_icon.dart';

/// The logo's bytes from the device, a chosen icon first and then the kept
/// logo, or null. Never the network: the palette is a nicety, and fetching
/// for it would tell the logo's host what is on (CLAUDE.md §6).

Future<Uint8List?> stationLogoBytes(Station? station) async {
  if (station == null) return null;
  final stored = decodeStationIcon(station.icon);
  if (stored != null) return stored;
  if (kIsWeb) return null;
  final kept = StationLogoCache.pathFor(station.favicon);
  if (kept == null) return null;
  try {
    return await File(kept).readAsBytes();
  } on Object {
    return null;
  }
}

/// [station]'s logo filling its box, from the same places a station row
/// draws it, or [fallback] when there is none.
///
/// 20261225 gjw Stored icons and kept logos are 96 pixels wide
/// (stationIconWidth), so drawn large they are soft. That is the price of
/// never fetching a logo twice; the medium filter keeps the softness even
/// rather than blocky.

class FullscreenLogo extends StatelessWidget {
  const FullscreenLogo({
    super.key,
    required this.station,
    required this.fallback,
    this.fit = BoxFit.contain,
  });

  final Station? station;

  final Widget fallback;

  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final station = this.station;
    if (station == null) return fallback;

    final stored = decodeStationIcon(station.icon);
    if (stored != null) {
      return Image.memory(
        stored,
        fit: fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
      );
    }

    final favicon = station.favicon;
    if (favicon == null || favicon.isEmpty) return fallback;

    if (kIsWeb) {
      return Image.network(
        favicon,
        fit: fit,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return ValueListenableBuilder<int>(
      valueListenable: StationLogoCache.changes,
      builder: (context, _, _) {
        final kept = StationLogoCache.pathFor(favicon);
        if (kept == null) {
          StationLogoCache.request(favicon);

          return fallback;
        }

        return Image.file(
          File(kept),
          fit: fit,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => fallback,
        );
      },
    );
  }
}
