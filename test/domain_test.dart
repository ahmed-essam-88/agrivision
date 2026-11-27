import 'package:flutter_test/flutter_test.dart';
import 'package:agrivision/data/knowledge.dart';
import 'package:agrivision/services/classifier.dart';

void main() {
  final crop = CropInfo({'id': 't', 'ar': 'x', 'en': 'x', 'cat': 'c', 'kcIni': 0.4, 'kcMid': 1.2, 'kcEnd': 0.6, 'stages': [20, 30, 40, 10], 'days': 100, 'waterMm': 500});
  test('Kc curve follows FAO-56 stages', () {
    expect(crop.kcAt(0), 0.4);
    expect(crop.kcAt(20), 0.4);
    expect(crop.kcAt(35), closeTo(0.8, 1e-9));
    expect(crop.kcAt(60), 1.2);
    expect(crop.kcAt(95), closeTo(0.9, 1e-9));
    expect(crop.kcAt(500), 0.6);
  });
  test('disease key mapping', () {
    expect(diseaseKey('Apple___Apple_scab'), 'apple_scab');
    expect(diseaseKey('Tomato___healthy'), 'healthy');
  });
}
