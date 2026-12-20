import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const AutivoApp());
  // Queue left over from the previous session is uploaded from here. It must
  // not delay the first frame, so it runs unawaited.
  unawaited(drainOutboxOnStartup());
}
