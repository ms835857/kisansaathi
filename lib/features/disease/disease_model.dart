import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/native.dart';
import 'package:image/image.dart' as img;

import 'disease_config.dart';

class DiseasePrediction {
  final String label;
  final double confidence;
  final Map<String, dynamic> info;

  const DiseasePrediction(this.label, this.confidence, this.info);
}

class DiseaseModel {
  Interpreter? _interpreter;
  List<String> _labels = [];
  Map<String, dynamic> _info = {};

  Future<void> load() async {
    if (_interpreter != null) return;
    final labelsText = await rootBundle.loadString(diseaseLabelsAsset);
    final labels = labelsText
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.trim().replaceFirst(RegExp(r'^\d+\s+'), ''))
        .toList();
    final info = jsonDecode(
      await rootBundle.loadString(diseaseInfoAsset),
    ) as Map<String, dynamic>;
    final interpreter = await Interpreter.fromAsset(diseaseModelAsset);
    final inputShape = interpreter.getInputTensors().single.shape;
    final outputShape = interpreter.getOutputTensors().single.shape;
    debugPrint('Disease model input: $inputShape; output: $outputShape');
    if (!listEquals(inputShape, [1, diseaseImageSize, diseaseImageSize, 3]) ||
        !listEquals(outputShape, [1, labels.length]) ||
        labels.length != 8) {
      interpreter.close();
      throw StateError('Disease model has unexpected tensor dimensions.');
    }
    _labels = labels;
    _info = info;
    _interpreter = interpreter;
  }

  DiseasePrediction predict(Uint8List bytes) {
    final interpreter = _interpreter;
    if (interpreter == null) throw StateError('Disease model is not loaded.');
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Unsupported photo.');
    // Apply phone EXIF rotation before taking the centre of the visible photo.
    final oriented = img.bakeOrientation(decoded);
    final side = math.min(oriented.width, oriented.height);
    final cropped = img.copyCrop(
      oriented,
      x: (oriented.width - side) ~/ 2,
      y: (oriented.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final resized = img.copyResize(
      cropped,
      width: diseaseImageSize,
      height: diseaseImageSize,
    );
    final input = Float32List(diseaseImageSize * diseaseImageSize * 3);
    var offset = 0;
    for (var y = 0; y < diseaseImageSize; y++) {
      for (var x = 0; x < diseaseImageSize; x++) {
        final pixel = resized.getPixel(x, y);
        input[offset++] = pixel.r / 127.5 - 1;
        input[offset++] = pixel.g / 127.5 - 1;
        input[offset++] = pixel.b / 127.5 - 1;
      }
    }
    final output = Float32List(_labels.length);
    interpreter.run(input, output);
    var best = 0;
    for (var i = 1; i < output.length; i++) {
      if (output[i] > output[best]) best = i;
    }
    final label = _labels[best];
    final info = _info[label];
    if (info is! Map<String, dynamic>) {
      throw StateError('No disease advice for $label.');
    }
    return DiseasePrediction(label, output[best], info);
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
