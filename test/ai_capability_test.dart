import 'package:flutter_test/flutter_test.dart';
import 'package:simon_ledger_flutter/core/repositories/ai_bookkeeping_repository.dart';

void main() {
  test('capability parses remaining quota without breaking older payloads', () {
    final capability = AiCapability.fromJson({
      'textAvailable': true,
      'voiceAvailable': true,
      'draftSchemaVersion': 2,
      'remainingParse': 28,
      'remainingTranscribe': 30,
      'dailyLimit': 30,
    });
    expect(capability.remainingParse, 28);
    expect(capability.remainingTranscribe, 30);
    expect(capability.dailyLimit, 30);

    final legacy = AiCapability.fromJson({
      'textAvailable': true,
      'voiceAvailable': false,
      'draftSchemaVersion': 1,
    });
    expect(legacy.remainingParse, 0);
    expect(legacy.remainingTranscribe, 0);
    expect(legacy.dailyLimit, 0);
  });
}
