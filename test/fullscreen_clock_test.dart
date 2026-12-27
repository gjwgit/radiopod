/// The fullscreen clock's date line.
///
// Time-stamp: <Sunday 2026-12-27 10:00:00 +1100 Graham Williams>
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

import 'package:radiopod/screens/fullscreen_widgets/fullscreen_clock.dart';

void main() {
  test('day, date, month and year, no commas', () {
    expect(dateText(DateTime(2026, 12, 27)), 'Sunday 27 December 2026');
    expect(dateText(DateTime(2027, 1, 4)), 'Monday 4 January 2027');
  });
  test('the time with and without seconds, 24 and 12 hour', () {
    const local = DefaultMaterialLocalizations();
    final t = DateTime(2026, 12, 27, 14, 5, 9);
    expect(clockText(t, local, h24: true), '14:05:09');
    expect(clockText(t, local, h24: true, seconds: false), '14:05');
    expect(clockText(t, local, h24: false), '2:05:09 PM');
    expect(clockText(t, local, h24: false, seconds: false), '2:05 PM');
  });
}
