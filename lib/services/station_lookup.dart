/// Fill in a station's details from Radio-Browser by its stream address.
///
// Time-stamp: <Wednesday 2026-10-14 10:00:00 +1100 Graham Williams>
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

import 'package:flutter/foundation.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/services/radio_browser.dart';
import 'package:radiopod/utils/stream_url.dart';

/// [current] with the facts from Radio-Browser's record [found] beneath it.
///
/// What the listener typed or chose stays theirs: the name, the address,
/// the picture, the reconnect setting, and the local id that playlists
/// hold. Everything else — country, language, codec, bitrate, tags, the
/// Radio-Browser id — comes from the record. Pure, so it can be tested
/// without a network.

Station withRadioBrowserDetails(Station current, Station found) =>
    found.copyWith(
      id: current.id,
      name: current.name,
      url: current.url,
      icon: current.icon,
      reconnectOnEnd: current.reconnectOnEnd,
    );

/// The station for a stream address pasted into Subscribe.
///
/// 20261223 gjw Replaces the New station dialog. Radio-Browser's record for
/// the address is used when there is one, keeping the address as pasted, so
/// the country, codec, bitrate and logo come with it. Otherwise, or when
/// Radio-Browser cannot be reached, a bare station named after the host: a
/// pasted stream must not fail to play because a third party did.

Future<Station> stationAtUrl(String url) async {
  final bare = stationFromUrl(url);

  try {
    final found = await RadioBrowser.byUrl(bare.url);
    if (found != null) return found.copyWith(url: bare.url);
  } catch (e) {
    debugPrint('[StationLookup] no details for ${bare.url}: $e');
  }

  return bare;
}
