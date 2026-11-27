import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

/// Single on-device store. Everything the user creates stays on the phone
/// (SharedPreferences JSON). Community posts live in Firestore, not here.
class Store extends ChangeNotifier {
  final SharedPreferences _p;
  Store(this._p) {
    settings = _load('settings', (j) => AppSettings.fromJson(j)) ?? AppSettings();
    farms = _list('farms', Farm.fromJson);
    crops = _list('crops', FarmCrop.fromJson);
    activities = _list('acts', Activity.fromJson);
    irrigations = _list('irr', IrrigationRecord.fromJson);
    analyses = _list('analyses', Analysis.fromJson);
    customCrops = (_p.getStringList('customCrops') ?? []).map((s) => Map<String, dynamic>.from(jsonDecode(s))).toList();
    bookmarks = (_p.getStringList('bookmarks') ?? []).toList();
    history = (_p.getStringList('history') ?? []).toList();
    savedPosts = (_p.getStringList('savedPosts') ?? []).toList();
    topics = (_p.getStringList('topics') ?? []).toList();
    likedPosts = (_p.getStringList('liked') ?? []).toList();
    userName = _p.getString('userName') ?? '';
    plantChat = _p.getString('chatDraft') ?? '';
  }

  late AppSettings settings;
  late List<Farm> farms;
  late List<FarmCrop> crops;
  late List<Activity> activities;
  late List<IrrigationRecord> irrigations;
  late List<Analysis> analyses;
  late List<Map<String, dynamic>> customCrops;
  late List<String> bookmarks, history, savedPosts, topics, likedPosts;
  String userName = '';
  String plantChat = '';

  T? _load<T>(String k, T Function(Map<String, dynamic>) f) {
    final s = _p.getString(k);
    if (s == null) return null;
    try { return f(Map<String, dynamic>.from(jsonDecode(s))); } catch (_) { return null; }
  }

  List<T> _list<T>(String k, T Function(Map<String, dynamic>) f) {
    final l = _p.getStringList(k) ?? [];
    final out = <T>[];
    for (final s in l) {
      try { out.add(f(Map<String, dynamic>.from(jsonDecode(s)))); } catch (_) {}
    }
    return out;
  }

  Future<void> _saveList(String k, Iterable<Map<String, dynamic>> l) =>
      _p.setStringList(k, l.map(jsonEncode).toList());

  Future<void> saveSettings() async {
    await _p.setString('settings', jsonEncode(settings.toJson()));
    notifyListeners();
  }

  Future<void> saveFarms() async { await _saveList('farms', farms.map((e) => e.toJson())); notifyListeners(); }
  Future<void> saveCrops() async { await _saveList('crops', crops.map((e) => e.toJson())); notifyListeners(); }
  Future<void> saveActivities() async { await _saveList('acts', activities.map((e) => e.toJson())); notifyListeners(); }
  Future<void> saveIrrigations() async { await _saveList('irr', irrigations.map((e) => e.toJson())); notifyListeners(); }
  Future<void> saveAnalyses() async { await _saveList('analyses', analyses.map((e) => e.toJson())); notifyListeners(); }
  Future<void> saveCustomCrops() async { await _p.setStringList('customCrops', customCrops.map(jsonEncode).toList()); notifyListeners(); }

  Future<void> saveLists() async {
    await _p.setStringList('bookmarks', bookmarks);
    await _p.setStringList('history', history);
    await _p.setStringList('savedPosts', savedPosts);
    await _p.setStringList('topics', topics);
    await _p.setStringList('liked', likedPosts);
    notifyListeners();
  }

  Future<void> setUserName(String n) async { userName = n; await _p.setString('userName', n); notifyListeners(); }

  /// Caches the last weather response so the app works offline.
  String? weatherCache(String key) => _p.getString('wx_$key');
  Future<void> setWeatherCache(String key, String json) => _p.setString('wx_$key', json);

  /// Removes every user record on this phone (account deletion / reset).
  Future<void> wipeAll() async {
    await _p.clear();
    settings = AppSettings();
    farms = []; crops = []; activities = []; irrigations = []; analyses = [];
    customCrops = []; bookmarks = []; history = []; savedPosts = []; topics = []; likedPosts = [];
    userName = '';
    notifyListeners();
  }

  /// Full JSON export of everything stored on the phone.
  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'app': 'AgriVision', 'exported': DateTime.now().toIso8601String(),
        'settings': settings.toJson(),
        'farms': farms.map((e) => e.toJson()).toList(),
        'crops': crops.map((e) => e.toJson()).toList(),
        'activities': activities.map((e) => e.toJson()).toList(),
        'irrigation': irrigations.map((e) => e.toJson()).toList(),
        'analyses': analyses.map((e) => e.toJson()).toList(),
        'customCrops': customCrops,
        'bookmarks': bookmarks, 'readingHistory': history,
      });

  // helpers
  Farm? farmById(String id) { for (final f in farms) { if (f.id == id) return f; } return null; }
  FarmCrop? cropById(String id) { for (final c in crops) { if (c.id == id) return c; } return null; }
}

class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child}) : super(notifier: store);
  static Store of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
  static Store read(BuildContext c) => (c.getInheritedWidgetOfExactType<StoreScope>())!.notifier!;
}
