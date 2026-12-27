/// FullscreenPreference — how the fullscreen player looks.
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

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:radiopod/utils/fullscreen_style.dart';

/// The fullscreen player's style, as chosen in Settings or with the button
/// on the player itself.
///
/// 20261226 gjw A DEVICE SETTING, like AfterCastPreference: a phone on the
/// bedside table and a desktop on a desk want different looks. Held in
/// [style] so the player and Settings follow each other, and loaded by
/// Player.init so the player opens in the chosen style, not the default.

class FullscreenPreference {
  FullscreenPreference._();

  static const _key = 'fullscreen_style';
  static const _secondsKey = 'fullscreen_clock_seconds';

  /// The style in use.

  static final style = ValueNotifier(FullscreenStyle.glow);

  /// Whether the Clock style shows the seconds. On by default; a clock
  /// whose last digits never stop changing can be too busy by the bed.

  static final seconds = ValueNotifier(true);

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      style.value = FullscreenStyle.fromName(prefs.getString(_key));
      seconds.value = prefs.getBool(_secondsKey) ?? true;
    } on Object catch (e) {
      debugPrint('[FullscreenPreference] could not read: $e');
    }
  }

  /// Use [choice] now and remember it.

  static Future<void> save(FullscreenStyle choice) async {
    style.value = choice;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, choice.name);
    } on Object catch (e) {
      debugPrint('[FullscreenPreference] could not write: $e');
    }
  }

  /// Show the Clock's seconds, or not, now and from now on.

  static Future<void> saveSeconds(bool on) async {
    seconds.value = on;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_secondsKey, on);
    } on Object catch (e) {
      debugPrint('[FullscreenPreference] could not write: $e');
    }
  }
}
