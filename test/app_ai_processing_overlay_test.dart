import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simon_ledger_flutter/core/theme/app_theme.dart';
import 'package:simon_ledger_flutter/core/widgets/app_ai_processing_overlay.dart';

Widget _host({
  required bool visible,
  bool disableAnimations = false,
  Brightness brightness = Brightness.light,
}) {
  return MaterialApp(
    theme: brightness == Brightness.dark
        ? AppTheme.darkTheme
        : AppTheme.lightTheme,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: Stack(
          children: [
            const Center(child: Text('底层内容')),
            if (visible)
              Positioned.fill(
                child: AppAiProcessingOverlay(
                  key: const ValueKey('ai-overlay'),
                  visible: true,
                  title: '正在识别小票',
                  subtitle: '图片仅用于识别，不会保存',
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('blur is only mounted while visible', (tester) async {
    await tester.pumpWidget(_host(visible: false));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('正在识别小票'), findsNothing);
  });

  testWidgets('visible overlay uses a fixed sigma ten blur surface', (
    tester,
  ) async {
    await tester.pumpWidget(_host(visible: true, disableAnimations: true));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsOneWidget);
    final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
    expect(
      filter.filter,
      ImageFilter.blur(
        sigmaX: AppAiProcessingOverlay.blurSigma,
        sigmaY: AppAiProcessingOverlay.blurSigma,
      ),
    );
    expect(AppAiProcessingOverlay.blurSigma, 10);
    expect(find.byType(RepaintBoundary), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(AppAiProcessingOverlay),
        matching: find.byType(AbsorbPointer),
      ),
      findsOneWidget,
    );
    expect(find.byType(ClipRRect), findsWidgets);
    expect(find.text('正在识别小票'), findsOneWidget);
    expect(find.text('图片仅用于识别，不会保存'), findsOneWidget);
    final semanticsWidget = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byType(AppAiProcessingOverlay),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(semanticsWidget.properties.label, '正在识别小票');
    expect(semanticsWidget.properties.liveRegion, isTrue);
  });

  testWidgets('visible overlay takes over input', (tester) async {
    await tester.pumpWidget(_host(visible: true, disableAnimations: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('底层内容'), warnIfMissed: false);
    expect(tester.takeException(), isNull);
    expect(find.byType(AppAiProcessingOverlay), findsOneWidget);
  });

  testWidgets('reduced motion renders a static halo and settles', (
    tester,
  ) async {
    await tester.pumpWidget(_host(visible: true, disableAnimations: true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme uses the stronger surface veil', (tester) async {
    await tester.pumpWidget(
      _host(
        visible: true,
        disableAnimations: true,
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    final box = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(AppAiProcessingOverlay),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(box.color.a, closeTo(0.74, 0.001));
  });
}
