import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'widgets/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  windowManager.waitUntilReadyToShow().then((_) async {
    await windowManager.show();
    await windowManager.focus();
  });
  runApp(const LocalLlmApp());
}
