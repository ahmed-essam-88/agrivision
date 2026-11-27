import 'dart:convert';
import 'package:flutter/services.dart';
import '../core/store.dart';

class CropInfo {
  final Map<String, dynamic> j;
  CropInfo(this.j);
  String get id => j['id'];
  String name(bool ar) => (ar ? j['ar'] : j['en']) as String;
  String get sci => j['sci'] ?? '';
  String get cat => j['cat'];
  double get kcIni => (j['kcIni'] as num).toDouble();
  double get kcMid => (j['kcMid'] as num).toDouble();
  double get kcEnd => (j['kcEnd'] as num).toDouble();
  List<int> get stages => List<int>.from(j['stages'] ?? [20, 30, 40, 20]);
  int get days => (j['days'] as num).toInt();
  int get waterMm => (j['waterMm'] as num).toInt();
  String field(String k, bool ar) {
    final v = j[k];
    if (v is Map) return (ar ? v['ar'] : v['en'])?.toString() ?? (v['en'] ?? '').toString();
    return v?.toString() ?? '';
  }
  List<String> list(String k, bool ar) => (j[k] as List? ?? [])
      .map((e) => ((ar ? e['ar'] : e['en']) ?? e['en'] ?? '').toString()).toList();
  bool get custom => j['custom'] == true;

  /// Crop coefficient for a given day since planting (FAO-56 four-stage curve).
  double kcAt(int day) {
    final s = stages;
    if (day < 0) day = 0;
    if (day <= s[0]) return kcIni;
    if (day <= s[0] + s[1]) return kcIni + (kcMid - kcIni) * (day - s[0]) / s[1];
    if (day <= s[0] + s[1] + s[2]) return kcMid;
    final late = day - s[0] - s[1] - s[2];
    if (late <= s[3]) return kcMid + (kcEnd - kcMid) * late / s[3];
    return kcEnd;
  }

  String stageName(int day, bool ar) {
    final s = stages;
    if (day <= s[0]) return ar ? 'البداية (إنبات)' : 'Initial (establishment)';
    if (day <= s[0] + s[1]) return ar ? 'التطور الخضري' : 'Development';
    if (day <= s[0] + s[1] + s[2]) return ar ? 'منتصف الموسم' : 'Mid-season';
    return ar ? 'نهاية الموسم' : 'Late season';
  }
}

class Article {
  final Map<String, dynamic> j;
  Article(this.j);
  String get id => j['id'];
  String get cat => j['cat'];
  String title(bool ar) => (ar ? j['title']['ar'] : j['title']['en']);
  String desc(bool ar) => (ar ? j['desc']['ar'] : j['desc']['en']);
  String body(bool ar) => (ar ? j['body']['ar'] : j['body']['en']);
  String get source => j['source'] ?? '';
  String get updated => j['updated'] ?? '';
  List<String> get related => List<String>.from(j['related'] ?? []);
}

class Knowledge {
  static late List<CropInfo> baseCrops;
  static late Map<String, dynamic> diseases;
  static late List<Article> articles;
  static late List<String> labels;
  static late Map<String, dynamic> modelCard;

  static Future<void> load() async {
    baseCrops = (jsonDecode(await rootBundle.loadString('assets/data/crops.json')) as List)
        .map((e) => CropInfo(Map<String, dynamic>.from(e))).toList();
    diseases = Map<String, dynamic>.from(jsonDecode(await rootBundle.loadString('assets/data/diseases.json')));
    articles = (jsonDecode(await rootBundle.loadString('assets/data/articles.json')) as List)
        .map((e) => Article(Map<String, dynamic>.from(e))).toList();
    labels = List<String>.from(jsonDecode(await rootBundle.loadString('assets/ml/labels.json')));
    modelCard = Map<String, dynamic>.from(jsonDecode(await rootBundle.loadString('assets/data/model_card.json')));
  }

  static List<CropInfo> allCrops(Store s) =>
      [...baseCrops, ...s.customCrops.map((m) => CropInfo({...m, 'custom': true}))];

  static CropInfo? crop(Store s, String id) {
    for (final c in allCrops(s)) { if (c.id == id) return c; }
    return null;
  }

  static Article? article(String id) {
    for (final a in articles) { if (a.id == id) return a; }
    return null;
  }
}
