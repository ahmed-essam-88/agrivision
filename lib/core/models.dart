import 'dart:convert';

String newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

class AppSettings {
  String lang; // ar | en
  String themeMode; // system | light | dark
  String areaUnit; // feddan | hectare | m2
  String tempUnit; // c | f
  String role; // farmer | student | researcher | gardener | business | institution | other
  bool onboarded;
  bool consent;
  bool notifIrrigation, notifInspection, notifWeather, notifTasks;
  double textScale;
  bool highContrast;
  AppSettings({
    this.lang = 'ar',
    this.themeMode = 'system',
    this.areaUnit = 'feddan',
    this.tempUnit = 'c',
    this.role = 'gardener',
    this.onboarded = false,
    this.consent = false,
    this.notifIrrigation = true,
    this.notifInspection = true,
    this.notifWeather = true,
    this.notifTasks = true,
    this.textScale = 1.0,
    this.highContrast = false,
  });
  Map<String, dynamic> toJson() => {
        'lang': lang, 'themeMode': themeMode, 'areaUnit': areaUnit, 'tempUnit': tempUnit,
        'role': role, 'onboarded': onboarded, 'consent': consent,
        'nIrr': notifIrrigation, 'nIns': notifInspection, 'nWea': notifWeather, 'nTask': notifTasks,
        'textScale': textScale, 'hc': highContrast,
      };
  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        lang: j['lang'] ?? 'ar', themeMode: j['themeMode'] ?? 'system',
        areaUnit: j['areaUnit'] ?? 'feddan', tempUnit: j['tempUnit'] ?? 'c',
        role: j['role'] ?? 'gardener', onboarded: j['onboarded'] ?? false,
        consent: j['consent'] ?? false,
        notifIrrigation: j['nIrr'] ?? true, notifInspection: j['nIns'] ?? true,
        notifWeather: j['nWea'] ?? true, notifTasks: j['nTask'] ?? true,
        textScale: (j['textScale'] ?? 1.0).toDouble(), highContrast: j['hc'] ?? false,
      );
  AppSettings copy() => AppSettings.fromJson(toJson());
}

class Farm {
  String id, name, placeName, soil, irrigation, notes;
  double lat, lon;
  double areaM2;
  List<String> images;
  DateTime created;
  Farm({String? id, required this.name, this.placeName = '', this.soil = 'loam',
    this.irrigation = 'drip', this.notes = '', this.lat = 30.0444, this.lon = 31.2357,
    this.areaM2 = 4200.83, List<String>? images, DateTime? created})
      : id = id ?? newId(), images = images ?? [], created = created ?? DateTime.now();
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'place': placeName, 'soil': soil,
        'irr': irrigation, 'notes': notes, 'lat': lat, 'lon': lon, 'area': areaM2,
        'images': images, 'created': created.toIso8601String()};
  factory Farm.fromJson(Map<String, dynamic> j) => Farm(id: j['id'], name: j['name'] ?? '',
      placeName: j['place'] ?? '', soil: j['soil'] ?? 'loam', irrigation: j['irr'] ?? 'drip',
      notes: j['notes'] ?? '', lat: (j['lat'] ?? 30.0444).toDouble(), lon: (j['lon'] ?? 31.2357).toDouble(),
      areaM2: (j['area'] ?? 4200.83).toDouble(), images: List<String>.from(j['images'] ?? []),
      created: DateTime.tryParse(j['created'] ?? ''));
}

/// A crop planted on a farm.
class FarmCrop {
  String id, farmId, cropId, label, notes, status; // status: growing | harvested | failed
  DateTime planted;
  DateTime? harvested;
  DateTime? lastIrrigation;
  double? manualMoisture; // 0-100, user estimate only
  FarmCrop({String? id, required this.farmId, required this.cropId, required this.label,
      required this.planted, this.harvested, this.notes = '', this.status = 'growing',
      this.lastIrrigation, this.manualMoisture}) : id = id ?? newId();
  Map<String, dynamic> toJson() => {'id': id, 'farmId': farmId, 'cropId': cropId, 'label': label,
        'planted': planted.toIso8601String(), 'harvested': harvested?.toIso8601String(),
        'notes': notes, 'status': status, 'lastIrr': lastIrrigation?.toIso8601String(), 'moist': manualMoisture};
  factory FarmCrop.fromJson(Map<String, dynamic> j) => FarmCrop(id: j['id'], farmId: j['farmId'],
      cropId: j['cropId'], label: j['label'] ?? '', planted: DateTime.parse(j['planted']),
      harvested: DateTime.tryParse(j['harvested'] ?? ''), notes: j['notes'] ?? '',
      status: j['status'] ?? 'growing', lastIrrigation: DateTime.tryParse(j['lastIrr'] ?? ''),
      manualMoisture: (j['moist'] as num?)?.toDouble());
}

class Activity {
  String id, farmId, type, note;
  String? farmCropId;
  DateTime date;
  Activity({String? id, required this.farmId, this.farmCropId, required this.type, this.note = '', DateTime? date})
      : id = id ?? newId(), date = date ?? DateTime.now();
  Map<String, dynamic> toJson() => {'id': id, 'farmId': farmId, 'fc': farmCropId, 'type': type, 'note': note, 'date': date.toIso8601String()};
  factory Activity.fromJson(Map<String, dynamic> j) => Activity(id: j['id'], farmId: j['farmId'], farmCropId: j['fc'],
      type: j['type'] ?? 'other', note: j['note'] ?? '', date: DateTime.tryParse(j['date'] ?? ''));
}

class IrrigationRecord {
  String id, farmCropId;
  DateTime date;
  double mm; // net depth applied
  double liters; // volume applied (estimate)
  String source; // plan | manual
  IrrigationRecord({String? id, required this.farmCropId, DateTime? date, required this.mm, this.liters = 0, this.source = 'manual'})
      : id = id ?? newId(), date = date ?? DateTime.now();
  Map<String, dynamic> toJson() => {'id': id, 'fc': farmCropId, 'date': date.toIso8601String(), 'mm': mm, 'l': liters, 'src': source};
  factory IrrigationRecord.fromJson(Map<String, dynamic> j) => IrrigationRecord(id: j['id'], farmCropId: j['fc'],
      date: DateTime.tryParse(j['date'] ?? ''), mm: (j['mm'] ?? 0).toDouble(), liters: (j['l'] ?? 0).toDouble(), source: j['src'] ?? 'manual');
}

class Analysis {
  String id;
  String? farmCropId;
  String imagePath;
  DateTime date;
  String status; // ok | uncertain | rejected
  String topLabel;
  double topConf;
  List<List<dynamic>> top3; // [label, conf]
  String plantPart, userNote, speciesHint;
  Analysis({String? id, this.farmCropId, required this.imagePath, DateTime? date, required this.status,
      this.topLabel = '', this.topConf = 0, List<List<dynamic>>? top3, this.plantPart = '', this.userNote = '', this.speciesHint = ''})
      : id = id ?? newId(), date = date ?? DateTime.now(), top3 = top3 ?? [];
  Map<String, dynamic> toJson() => {'id': id, 'fc': farmCropId, 'img': imagePath, 'date': date.toIso8601String(),
        'status': status, 'label': topLabel, 'conf': topConf, 'top3': top3, 'part': plantPart, 'note': userNote, 'hint': speciesHint};
  factory Analysis.fromJson(Map<String, dynamic> j) => Analysis(id: j['id'], farmCropId: j['fc'], imagePath: j['img'] ?? '',
      date: DateTime.tryParse(j['date'] ?? ''), status: j['status'] ?? 'ok', topLabel: j['label'] ?? '',
      topConf: (j['conf'] ?? 0).toDouble(), top3: (j['top3'] as List? ?? []).map((e) => List<dynamic>.from(e)).toList(),
      plantPart: j['part'] ?? '', userNote: j['note'] ?? '', speciesHint: j['hint'] ?? '');
}

class ChatMsg {
  final bool user;
  final String text;
  final List<String> sources;
  ChatMsg(this.user, this.text, [this.sources = const []]);
}

String encode(Object o) => jsonEncode(o);
