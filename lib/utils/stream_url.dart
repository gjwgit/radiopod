/// A stream address pasted into Subscribe in place of a search.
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

import 'package:uuid/uuid.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/utils/playlist_file.dart';

/// Whether [url] is something just_audio could be handed.
///
/// Deliberately permissive. Plain http is NOT rejected — a large share of
/// long-standing stations still stream over it, which is why the app ships
/// the cleartext exemptions — and no attempt is made to check the address
/// returns audio: the honest answer only arrives when the station is played.

bool isPlayableUrl(String url) {
  final uri = Uri.tryParse(url.trim());

  return uri != null &&
      (uri.isScheme('http') || uri.isScheme('https')) &&
      uri.host.isNotEmpty;
}

/// A station for a stream address that Radio-Browser does not list.
///
/// Named after the host, as a nameless playlist entry is; it can be renamed
/// in Properties once saved. Marked HLS from the address, the same test
/// Search applies, so its desktop quirks are not a mystery later.

Station stationFromUrl(String url) {
  final trimmed = url.trim();

  return Station(
    id: const Uuid().v4(),
    name: nameFromUrl(trimmed),
    url: trimmed,
    isHls: Uri.tryParse(trimmed)?.path.toLowerCase().endsWith('.m3u8') ?? false,
  );
}
