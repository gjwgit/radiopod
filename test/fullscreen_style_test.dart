/// Each fullscreen style builds, at phone and desktop sizes.
///
// Time-stamp: <Saturday 2026-12-26 10:00:00 +1100 Graham Williams>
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

import 'package:radiopod/screens/fullscreen_widgets/fullscreen_stage.dart';
import 'package:radiopod/utils/fullscreen_style.dart';

void main() {
  for (final size in const [Size(400, 800), Size(1600, 900)]) {
    for (final style in FullscreenStyle.values) {
      testWidgets('${style.label} at $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FullscreenStage(
                station: null,
                name: 'A station with a rather long name indeed',
                line: 'The song on air, also with a long title',
                playing: true,
                style: style,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 3));

        expect(tester.takeException(), isNull);
        expect(
          find.text('A station with a rather long name indeed'),
          findsOneWidget,
        );
      });
    }
  }
}
