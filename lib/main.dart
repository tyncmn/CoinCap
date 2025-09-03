import 'package:coincap/app.dart';
import 'package:coincap/config/dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Dependencies.init();
  runApp(const App());
}
