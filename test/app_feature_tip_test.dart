import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simon_ledger_flutter/core/preferences/feature_tip_preference.dart';
import 'package:simon_ledger_flutter/core/theme/app_theme.dart';
import 'package:simon_ledger_flutter/core/widgets/app_feature_tip.dart';

void main() {
  Future<void> pumpTip(
    WidgetTester tester, {
    required VoidCallback onPressed,
    bool enabled = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: AppFeatureTip(
              tipId: 'add_transaction',
              message: '填好金额和分类，就能记下这一笔。',
              enabled: enabled,
              child: FilledButton(
                onPressed: onPressed,
                child: const Text('目标按钮'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tip shows once, and tapping the real button dismisses it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var taps = 0;
    await pumpTip(tester, onPressed: () => taps++);

    expect(find.text('填好金额和分类，就能记下这一笔。'), findsOneWidget);
    expect(find.text('知道了'), findsOneWidget);

    await tester.tap(find.text('目标按钮'));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(find.text('填好金额和分类，就能记下这一笔。'), findsNothing);
    expect(await FeatureTipPreference.hasSeen(null, 'add_transaction'), isTrue);
  });

  testWidgets('acknowledging the tip keeps it from returning', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpTip(tester, onPressed: () {});

    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();
    expect(find.text('知道了'), findsNothing);
    expect(await FeatureTipPreference.hasSeen(null, 'add_transaction'), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpTip(tester, onPressed: () {});
    expect(find.text('填好金额和分类，就能记下这一笔。'), findsNothing);
  });

  testWidgets('disabling the host removes the overlay without leaks', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpTip(tester, onPressed: () {});

    expect(find.text('知道了'), findsOneWidget);
    await pumpTip(tester, onPressed: () {}, enabled: false);

    expect(find.text('知道了'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
