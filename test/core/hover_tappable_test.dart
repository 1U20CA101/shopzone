import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopzone/core/widgets/hover_tappable.dart';

void main() {
  const Color idleColor = Color(0xFFABCDEF);
  const Color hoverColor = Color(0xFF123456);

  testWidgets('shows the hover colour under the mouse and handles taps', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HoverTappable(
              onTap: () => taps++,
              color: idleColor,
              hoverColor: hoverColor,
              borderRadius: BorderRadius.circular(8),
              semanticLabel: 'Hover target',
              child: const SizedBox(width: 120, height: 48),
            ),
          ),
        ),
      ),
    );

    Color materialColor() {
      return tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(HoverTappable),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
    }

    expect(materialColor(), idleColor);

    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.byType(HoverTappable)));
    await tester.pump();
    expect(materialColor(), hoverColor);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(materialColor(), idleColor);

    await tester.tap(find.byType(HoverTappable));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('exposes one labelled button and hides child semantics', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HoverTappable(
              onTap: () {},
              semanticLabel: 'Open cart',
              child: const Text('Cart'),
            ),
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Open cart'), findsOneWidget);
    expect(find.bySemanticsLabel('Cart'), findsNothing);
    handle.dispose();
  });
}
