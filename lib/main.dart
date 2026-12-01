import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'core/common/web_startup_reporter.dart';
import 'core/database/database_service.dart';

const _fullCjkFontAsset = 'assets/fonts/NotoSansSC-Regular.otf';

Future<void> _loadFullCjkFontAfterFirstFrame() async {
  if (!kIsWeb) {
    return;
  }
  final loader = FontLoader('NotoSansSC')
    ..addFont(rootBundle.load(_fullCjkFontAsset));
  await loader.load();
}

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
  if (kIsWeb) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        _loadFullCjkFontAfterFirstFrame().catchError((Object _) {}),
      );
    });
  }
}
