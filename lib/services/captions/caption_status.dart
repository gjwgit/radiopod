/// CaptionStatus — what live captions are doing.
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
/// Authors: Tony Chen

library;

/// What captions are doing, for the panel to say.

enum CaptionStatus {
  /// Switched off.
  off,

  /// The station on air needs a model that is not downloaded yet, and the
  /// listener has not yet agreed to fetch it.
  needsModel,

  /// Fetching the speech model, the first time captions are used.
  downloading,

  /// Loading the model, or connecting to the station.
  starting,

  /// Audio is arriving and being recognised.
  listening,

  /// Switched on, but nothing is playing.
  waiting,

  /// Something went wrong; [CaptionService.message] says what.
  failed,
}
