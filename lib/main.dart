import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/store.dart';
import 'data/knowledge.dart';
import 'services/auth.dart';
import 'services/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = Store(prefs);
  await Knowledge.load();
  await AuthService.init();
  await Notifier.init();
  runApp(StoreScope(store: store, child: const AgriVisionApp()));
}

// Keeps the import used when Firebase is not configured.
// ignore: unused_element
Type _fb = FirebaseApp;
