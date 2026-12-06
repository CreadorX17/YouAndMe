import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:you_and_me/Widgets/narrow.dart';

void main() {
  Future<EdgeInsets> padAt(WidgetTester t, double width) async {
    late EdgeInsets pad;
    t.view.physicalSize = Size(width, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Narrow(child: Builder(builder: (c) {
        pad = pagePad(c, h: 12, bottom: 96);
        return const SizedBox();
      })),
    ));
    return pad;
  }

  testWidgets('wide screens get side margins that center a 900 px column', (t) async {
    expect(await padAt(t, 1400), const EdgeInsets.fromLTRB(262, 0, 262, 96));
  });

  testWidgets('phones keep only the screen own padding', (t) async {
    expect(await padAt(t, 400), const EdgeInsets.fromLTRB(12, 0, 12, 96));
  });
}
