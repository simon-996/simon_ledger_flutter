import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'core/common/web_startup_reporter.dart';
import 'core/database/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  try {
    await dbService.init();
  } catch (_) {
    reportStartupStorageFailure();
    rethrow;
  }
  runApp(const ProviderScope(child: SimonLedgerApp()));
}
