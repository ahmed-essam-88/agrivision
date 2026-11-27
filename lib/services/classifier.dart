import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:onnxruntime/onnxruntime.dart';
import '../data/knowledge.dart';

/// Quality metrics computed from the photo before it reaches the model.
class ImageCheck {
  final bool decoded;
  final int width, height;
  final double blur; // variance of Laplacian on a 256px grayscale copy
  final double brightness; // 0-255 mean
  final double plantFraction; // share of pixels with plant-like colors
  final Float32List? input; // 1x3x224x224 normalised
  ImageCheck(this.decoded, this.width, this.height, this.blur, this.brightness,
      this.plantFraction, this.input);

  /// Issue codes; empty list means the image is usable.
  List<String> get issues {
    final l = <String>[];
    if (!decoded) return ['unreadable'];
    if (math.min(width, height) < 160) l.add('small');
    if (blur < 40) l.add('blurry');
    if (brightness < 45) l.add('dark');
    if (brightness > 225) l.add('bright');
    if (plantFraction < 0.12) l.add('noplant');
    return l;
  }
}

class Prediction {
  final String label;
  final double conf;
  Prediction(this.label, this.conf);
}

class DiagnosisResult {
  final ImageCheck check;
  final List<Prediction> top; // top 3
  DiagnosisResult(this.check, this.top);
}

// Runs in a background isolate.
ImageCheck _prepare(Uint8List bytes) {
  img.Image? im;
  try {
    im = img.decodeImage(bytes);
  } catch (_) {}
  if (im == null) return ImageCheck(false, 0, 0, 0, 0, 0, null);
  im = img.bakeOrientation(im);
  final w = im.width, h = im.height;

  // Quality metrics on a small copy.
  final small = img.copyResize(im, width: w >= h ? 256 : null, height: h > w ? 256 : null,
      interpolation: img.Interpolation.average);
  final gray = img.grayscale(small.clone());
  final sw = gray.width, sh = gray.height;
  double sum = 0;
  final g = List<double>.filled(sw * sh, 0);
  for (var y = 0; y < sh; y++) {
    for (var x = 0; x < sw; x++) {
      final v = gray.getPixel(x, y).r.toDouble();
      g[y * sw + x] = v;
      sum += v;
    }
  }
  final mean = sum / (sw * sh);
  double lm = 0, lv = 0;
  final lap = <double>[];
  for (var y = 1; y < sh - 1; y++) {
    for (var x = 1; x < sw - 1; x++) {
      final v = 4 * g[y * sw + x] - g[y * sw + x - 1] - g[y * sw + x + 1] - g[(y - 1) * sw + x] - g[(y + 1) * sw + x];
      lap.add(v);
      lm += v;
    }
  }
  lm /= lap.length;
  for (final v in lap) { lv += (v - lm) * (v - lm); }
  lv /= lap.length;

  // Plant-like color fraction (green, yellow-green, brown-yellow leaves).
  var plant = 0;
  for (var y = 0; y < small.height; y++) {
    for (var x = 0; x < small.width; x++) {
      final p = small.getPixel(x, y);
      final r = p.r.toDouble(), gg = p.g.toDouble(), b = p.b.toDouble();
      final mx = math.max(r, math.max(gg, b)), mn = math.min(r, math.min(gg, b));
      if (mx < 40) continue;
      final sat = mx == 0 ? 0 : (mx - mn) / mx;
      final green = gg >= r * 0.95 && gg > b * 1.08 && sat > 0.12;
      final yellowBrown = r > b * 1.25 && gg > b * 1.15 && sat > 0.25 && r < 235;
      if (green || yellowBrown) plant++;
    }
  }
  final plantFrac = plant / (small.width * small.height);

  // Model input: resize shortest edge to 256, center-crop 224, normalise to [-1, 1].
  final scale = 256 / math.min(w, h);
  final rw = (w * scale).round(), rh = (h * scale).round();
  final rs = img.copyResize(im, width: rw, height: rh, interpolation: img.Interpolation.linear);
  final x0 = (rw - 224) ~/ 2, y0 = (rh - 224) ~/ 2;
  final data = Float32List(3 * 224 * 224);
  const plane = 224 * 224;
  for (var y = 0; y < 224; y++) {
    for (var x = 0; x < 224; x++) {
      final p = rs.getPixel(x0 + x, y0 + y);
      final i = y * 224 + x;
      data[i] = (p.r / 255.0 - 0.5) / 0.5;
      data[plane + i] = (p.g / 255.0 - 0.5) / 0.5;
      data[2 * plane + i] = (p.b / 255.0 - 0.5) / 0.5;
    }
  }
  return ImageCheck(true, w, h, lv, mean, plantFrac, data);
}

class PlantClassifier {
  static OrtSession? _session;

  static Future<void> _ensure() async {
    if (_session != null) return;
    OrtEnv.instance.init();
    final raw = await rootBundle.load('assets/ml/plant.onnx');
    final opts = OrtSessionOptions()..setIntraOpNumThreads(2);
    _session = OrtSession.fromBuffer(raw.buffer.asUint8List(), opts);
  }

  static Future<ImageCheck> check(String path) async {
    final bytes = await File(path).readAsBytes();
    return compute(_prepare, bytes);
  }

  /// Runs the model on a prepared image. Call only when [check.issues] is empty
  /// or the user chose to continue anyway.
  static Future<DiagnosisResult> classify(ImageCheck c) async {
    await _ensure();
    final input = OrtValueTensor.createTensorWithDataList(c.input!, [1, 3, 224, 224]);
    final runOpts = OrtRunOptions();
    final out = _session!.run(runOpts, {'input': input});
    final probs = (out.first!.value as List).first as List;
    input.release();
    runOpts.release();
    for (final o in out) { o?.release(); }
    final p = probs.map((e) => (e as num).toDouble()).toList();
    final idx = List<int>.generate(p.length, (i) => i)..sort((a, b) => p[b].compareTo(p[a]));
    return DiagnosisResult(c, [for (final i in idx.take(3)) Prediction(Knowledge.labels[i], p[i])]);
  }
}

/// Parses a PlantVillage label such as "Tomato___Early_blight".
class LabelInfo {
  final String cropKey; // e.g. Tomato
  final String conditionKey; // e.g. Early_blight
  final bool healthy;
  LabelInfo(this.cropKey, this.conditionKey, this.healthy);
  factory LabelInfo.parse(String l) {
    final parts = l.split('___');
    final c = parts.first;
    final cond = parts.length > 1 ? parts[1] : '';
    return LabelInfo(c, cond, cond.toLowerCase().startsWith('healthy'));
  }
}

const cropNames = <String, List<String>>{
  // key: [ar, en, crop-library id]
  'Apple': ['تفاح', 'Apple', 'apple'],
  'Blueberry': ['توت أزرق', 'Blueberry', ''],
  'Cherry_(including_sour)': ['كرز', 'Cherry', ''],
  'Corn_(maize)': ['ذرة', 'Maize (corn)', 'maize'],
  'Grape': ['عنب', 'Grape', 'grape'],
  'Orange': ['برتقال', 'Orange', 'citrus'],
  'Peach': ['خوخ', 'Peach', ''],
  'Pepper,_bell': ['فلفل رومي', 'Bell pepper', 'pepper'],
  'Potato': ['بطاطس', 'Potato', 'potato'],
  'Raspberry': ['توت العليق', 'Raspberry', ''],
  'Soybean': ['فول الصويا', 'Soybean', ''],
  'Squash': ['كوسة', 'Squash', 'squash'],
  'Strawberry': ['فراولة', 'Strawberry', 'strawberry'],
  'Tomato': ['طماطم', 'Tomato', 'tomato'],
};

/// Maps a model label to the key in diseases.json.
String diseaseKey(String label) {
  final i = LabelInfo.parse(label);
  if (i.healthy) return 'healthy';
  final c = i.conditionKey;
  final crop = i.cropKey;
  if (c.startsWith('Apple_scab')) return 'apple_scab';
  if (c.startsWith('Black_rot')) return crop == 'Apple' ? 'apple_black_rot' : 'grape_black_rot';
  if (c.startsWith('Cedar_apple_rust')) return 'cedar_rust';
  if (c.startsWith('Powdery_mildew')) return 'powdery_mildew';
  if (c.startsWith('Cercospora')) return 'gray_leaf_spot';
  if (c.startsWith('Common_rust')) return 'common_rust';
  if (c.startsWith('Northern_Leaf_Blight')) return 'nlb';
  if (c.startsWith('Esca')) return 'esca';
  if (c.startsWith('Leaf_blight')) return 'grape_leaf_blight';
  if (c.startsWith('Haunglongbing')) return 'hlb';
  if (c.startsWith('Bacterial_spot')) return 'bacterial_spot';
  if (c.startsWith('Early_blight')) return 'early_blight';
  if (c.startsWith('Late_blight')) return 'late_blight';
  if (c.startsWith('Leaf_Mold')) return 'leaf_mold';
  if (c.startsWith('Septoria')) return 'septoria';
  if (c.startsWith('Spider_mites')) return 'spider_mites';
  if (c.startsWith('Target_Spot')) return 'target_spot';
  if (c.startsWith('Tomato_Yellow')) return 'tylcv';
  if (c.startsWith('Tomato_mosaic')) return 'tmv';
  if (c.startsWith('Leaf_scorch')) return 'leaf_scorch';
  return 'healthy';
}
