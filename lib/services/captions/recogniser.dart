/// Recogniser — on-device streaming speech recognition.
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

import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import 'package:radio_pcm/radio_pcm.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'package:radiopod/services/captions/recognised_text.dart';
import 'package:radiopod/services/captions/speech_model.dart';
import 'package:radiopod/services/captions/speech_model_store.dart';

/// A streaming recogniser running in its own isolate.
///
/// OFF THE UI ISOLATE because decoding is a synchronous FFI call. Even the
/// small model takes long enough per chunk to drop frames if it ran where
/// the list scrolls. Samples are passed across as TransferableTypedData, so
/// the only copy is the one the platform channel already made.

class Recogniser {
  Recogniser._(this._isolate, this._send, this._port, this._results);

  final Isolate _isolate;
  final SendPort _send;
  final ReceivePort _port;
  final StreamController<RecognisedText> _results;

  /// Everything recognised, in order.

  Stream<RecognisedText> get results => _results.stream;

  static Future<Recogniser> start(SpeechModel model) async {
    final d = (await SpeechModelStore.directoryOf(model)).path;
    final paths = {
      'encoder': '$d/${model.encoder}',
      'decoder': '$d/${model.decoder}',
      'joiner': '$d/${model.joiner}',
      'tokens': '$d/${model.tokens}',
    };
    final port = ReceivePort();
    final isolate = await Isolate.spawn(
      _recogniserMain,
      (port.sendPort, paths),
      debugName: 'captions',
      onError: port.sendPort,
    );

    final ready = Completer<SendPort>();
    final results = StreamController<RecognisedText>.broadcast();

    port.listen((message) {
      if (message is SendPort) {
        ready.complete(message);
      } else if (message is (String, bool)) {
        results.add(RecognisedText(message.$1, isFinal: message.$2));
      } else if (message is List && !ready.isCompleted) {
        // An uncaught error before the recogniser was up: most likely a
        // model file that is missing or corrupt.

        ready.completeError(StateError('${message.first}'));
      } else if (message is String && !ready.isCompleted) {
        ready.completeError(StateError(message));
      }
    });

    try {
      final send = await ready.future.timeout(const Duration(seconds: 30));

      return Recogniser._(isolate, send, port, results);
    } catch (_) {
      isolate.kill(priority: Isolate.immediate);
      port.close();
      await results.close();
      rethrow;
    }
  }

  void accept(Float32List samples) =>
      _send.send(TransferableTypedData.fromList([samples]));

  /// Forget the utterance in progress, as when the station changes.

  void reset() => _send.send('reset');

  void close() {
    _send.send('close');
    _port.close();
    unawaited(_results.close());

    // The worker frees the native recogniser and exits by itself; this is
    // only the backstop should it be stuck in a decode.

    Future<void>.delayed(
      const Duration(seconds: 2),
      () => _isolate.kill(priority: Isolate.immediate),
    );
  }
}

/// The worker isolate.
///
/// Endpoint rules are shorter than the sherpa-onnx defaults for the third
/// rule: broadcast speech rarely pauses, and a caption line that runs on for
/// twenty seconds is too long to read. Twelve seconds keeps lines to a
/// couple of sentences.

void _recogniserMain((SendPort, Map<String, String>) boot) {
  final (reply, paths) = boot;

  final sherpa.OnlineRecognizer recogniser;
  try {
    sherpa.initBindings();
    recogniser = sherpa.OnlineRecognizer(
      sherpa.OnlineRecognizerConfig(
        model: sherpa.OnlineModelConfig(
          transducer: sherpa.OnlineTransducerModelConfig(
            encoder: paths['encoder']!,
            decoder: paths['decoder']!,
            joiner: paths['joiner']!,
          ),
          tokens: paths['tokens']!,
          numThreads: 2,
          modelType: 'zipformer',
          debug: false,
        ),
        rule3MinUtteranceLength: 12,
      ),
    );
  } catch (e) {
    reply.send('The speech model could not be loaded: $e');

    return;
  }

  var stream = recogniser.createStream();
  var last = '';
  final inbox = ReceivePort();
  reply.send(inbox.sendPort);

  inbox.listen((message) {
    if (message is TransferableTypedData) {
      final samples = message.materialize().asFloat32List();
      stream.acceptWaveform(samples: samples, sampleRate: RadioPcm.sampleRate);
      while (recogniser.isReady(stream)) {
        recogniser.decode(stream);
      }

      final text = recogniser.getResult(stream).text.trim();
      final endpoint = recogniser.isEndpoint(stream);

      if (endpoint) {
        if (text.isNotEmpty) reply.send((text, true));
        recogniser.reset(stream);
        last = '';
      } else if (text != last) {
        reply.send((text, false));
        last = text;
      }
    } else if (message == 'reset') {
      stream.free();
      stream = recogniser.createStream();
      last = '';
    } else if (message == 'close') {
      stream.free();
      recogniser.free();
      inbox.close();
      debugPrint('[Recogniser] closed');
    }
  });
}
