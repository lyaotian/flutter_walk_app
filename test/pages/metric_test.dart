import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpIn(WidgetTester tester, double width, String value) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildWalkTheme(),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [WalkMetric(value: value, unit: 'km')],
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('宽度不够时缩小显示，不溢出', (tester) async {
    await pumpIn(tester, 200, '123.45');

    expect(tester.takeException(), isNull);
    expect(find.text('123.45'), findsOneWidget);
    expect(tester.getRect(find.text('123.45')).width, lessThanOrEqualTo(200));
  });

  testWidgets('宽度足够时保持原来的字号，不放大', (tester) async {
    await pumpIn(tester, 2000, '0.08');

    expect(tester.takeException(), isNull);
    // getRect 是屏幕上的实际大小（算上了缩放）；没有被缩小时等于 68 号字的行高
    expect(tester.getRect(find.text('0.08')).height, closeTo(68, 1));
  });
}
