import 'package:finance_app/app.dart';
import 'package:finance_app/config/app_config.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const FinanceApp());
}
