import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const AutivoApp());
  unawaited(drainOutboxOnStartup());
}
