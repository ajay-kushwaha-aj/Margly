import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  testWidgets('MarglyDoubleBackExit requires two back presses within 2 seconds to exit', (tester) async {
    bool exited = false;
    bool interceptedOnce = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyDoubleBackExit(
          language: AppLanguage.hi,
          onInterceptBack: () {
            if (!interceptedOnce) {
              interceptedOnce = true;
              return true;
            }
            return false;
          },
          onExit: () => exited = true,
          child: const Scaffold(body: Center(child: Text('Home'))),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // First back intercepted (e.g., returning from another tab to tab 0)
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exited, isFalse);
    expect(find.text('बाहर निकलने के लिए दोबारा बैक दबाएँ'), findsNothing);

    // First root back shows warning SnackBar
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exited, isFalse);
    expect(find.text('बाहर निकलने के लिए दोबारा बैक दबाएँ'), findsOneWidget);

    // Second back within 2s exits the app
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exited, isTrue);
  });

  test('MarglyTabHistory retraces exact visit order and deduplicates older tabs', () {
    var stack = const [0];
    stack = MarglyTabHistory.push(stack, 1); // [0, 1]
    stack = MarglyTabHistory.push(stack, 2); // [0, 1, 2]
    stack = MarglyTabHistory.push(stack, 3); // [0, 1, 2, 3]
    expect(stack, [0, 1, 2, 3]);

    // Revisiting tab 1 moves it to top -> [0, 2, 3, 1]
    stack = MarglyTabHistory.push(stack, 1);
    expect(stack, [0, 2, 3, 1]);

    // Popping retraces exact back path: 1 -> 3 -> 2 -> 0 -> null (double-back exits)
    var p = MarglyTabHistory.pop(stack);
    expect(p!.$2, 3);
    p = MarglyTabHistory.pop(p.$1);
    expect(p!.$2, 2);
    p = MarglyTabHistory.pop(p.$1);
    expect(p!.$2, 0);
    expect(MarglyTabHistory.pop(p.$1), isNull);
  });
}
