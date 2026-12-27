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

import 'package:radiopod/screens/fullscreen_widgets/fullscreen_clock.dart';

void main() {
  test('day, date, month and year, no commas', () {
    expect(dateText(DateTime(2026, 12, 27)), 'Sunday 27 December 2026');
    expect(dateText(DateTime(2027, 1, 4)), 'Monday 4 January 2027');
  });
}
