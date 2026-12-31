import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tts_text_mp3_mobile/screens/app_information_screen.dart';
import 'package:tts_text_mp3_mobile/widgets/screen_padding.dart';

void main() {
  const bars = EdgeInsets.fromLTRB(44, 24, 48, 32);

  testWidgets('fixed footer consumes bottom inset exactly once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: bars),
        child: Builder(
          builder: (context) {
            expect(
              screenPadding(context, hasBottomBar: true),
              const EdgeInsets.fromLTRB(60, 16, 64, 16),
            );
            return const SizedBox();
          },
        ),
      ),
    );
  });

  testWidgets('privacy text clears side bars and scrolls above navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: bars, viewPadding: bars),
            child: const PrivacyScreen(),
          ),
        ),
      ),
    );
    final content = find.byType(SelectionArea);
    expect(tester.getTopLeft(content).dx, 60);
    expect(tester.getTopRight(content).dx, 800 - 64);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(content).dy, lessThanOrEqualTo(600 - 48));
    expect(tester.takeException(), isNull);
  });
}
