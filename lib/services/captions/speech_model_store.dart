/// SpeechModelStore — downloaded speech models, on the device.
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

import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:radio_pcm/radio_pcm.dart';

import 'package:radiopod/services/captions/speech_model.dart';

/// Where a downloaded model lives, and the download itself.
///
/// Models go in Application Support rather than Caches, so iOS does not
/// quietly delete them under storage pressure and leave captions asking for
/// a download again. They are excluded from the device backup instead: they
/// can always be fetched again, and 45 MB of someone's iCloud is not ours to
/// spend.

class SpeechModelStore {
  SpeechModelStore._();

  /// Written last, so a download that was interrupted is never mistaken for
  /// a complete one.

  static const _marker = '.complete';

  static Future<Directory> directoryOf(SpeechModel model) async {
    final support = await getApplicationSupportDirectory();

    return Directory('${support.path}/speech_models/${model.id}');
  }

  static Future<bool> isInstalled(SpeechModel model) async =>
      File('${(await directoryOf(model)).path}/$_marker').exists();

  /// Fetch every file of [model], reporting overall progress from 0 to 1.
  ///
  /// Each file is written to a `.part` name and renamed once its length
  /// matches what the server promised and its SHA-256 matches
  /// [SpeechModel.sha256], so a dropped connection or a substituted file
  /// leaves nothing that looks usable. [cancelled] is polled between chunks.

  static Future<void> download(
    SpeechModel model, {
    required void Function(double progress) onProgress,
    required bool Function() cancelled,
  }) async {
    final dir = await directoryOf(model);
    await dir.create(recursive: true);

    final client = http.Client();
    var received = 0;
    try {
      for (final name in model.files) {
        final response = await client.send(
          http.Request('GET', model.uriOf(name)),
        );
        if (response.statusCode != 200) {
          throw HttpException(
            'The model server answered with HTTP ${response.statusCode}.',
          );
        }

        final part = File('${dir.path}/$name.part');
        final sink = part.openWrite();
        var written = 0;
        var stopped = false;
        try {
          await for (final chunk in response.stream) {
            if (cancelled()) {
              stopped = true;
              break;
            }
            sink.add(chunk);
            written += chunk.length;
            received += chunk.length;
            onProgress((received / model.bytes).clamp(0, 1).toDouble());
          }
        } finally {
          await sink.close();
        }

        if (stopped) {
          await delete(model);

          return;
        }

        final expected = response.contentLength;
        if (expected != null && expected != written) {
          throw const HttpException('The model download was cut short.');
        }

        // 20261221 gjw The model is loaded by native code, so check it is
        // exactly the file expected before it is given its real name.

        final digest = await crypto.sha256.bind(part.openRead()).first;
        if ('$digest' != model.sha256[name]) {
          await part.delete();
          throw HttpException(
            'The model file $name failed its integrity check.',
          );
        }
        await part.rename('${dir.path}/$name');
      }

      await File('${dir.path}/$_marker').writeAsString(model.id);
      await RadioPcm.excludeFromBackup(dir.path);
    } finally {
      client.close();
    }
  }

  static Future<void> delete(SpeechModel model) async {
    final dir = await directoryOf(model);
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
