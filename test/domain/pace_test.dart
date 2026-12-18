import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/domain/formatters.dart';

void main() {
  test('常见步行速度的配速', () {
    expect(fmtPace(5.0), "12'00\"");
    expect(fmtPace(6.0), "10'00\"");
    expect(fmtPace(5.2425), "11'27\"");
  });

  test('秒数补零', () {
    expect(fmtPace(3600 / 605), "10'05\"");
  });

  test('几乎没动 / 非法值 / 慢于每公里 1 小时：没有配速', () {
    expect(fmtPace(0), isNull);
    expect(fmtPace(0.4), isNull);
    expect(fmtPace(-3), isNull);
    expect(fmtPace(double.nan), isNull);
    expect(fmtPace(double.infinity), isNull);
    expect(fmtPace(0.9), isNull, reason: '3600 / 0.9 = 4000 秒，超过 1 小时');
  });

  test('刚好每公里 1 小时以内', () {
    expect(fmtPace(1.0), isNull, reason: '3600 秒，不显示');
    expect(fmtPace(1.01), "59'24\"");
  });
}
