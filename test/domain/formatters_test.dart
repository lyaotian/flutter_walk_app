import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/domain/formatters.dart';

void main() {
  test('sessionTitle 按开始小时命名', () {
    String at(int h, [int m = 0]) => sessionTitle(DateTime(2026, 12, 15, h, m));
    expect(at(5), '清晨步行');
    expect(at(8, 59), '清晨步行');
    expect(at(9), '上午步行');
    expect(at(12), '午间步行');
    expect(at(14), '午后步行');
    expect(at(18, 12), '傍晚步行');
    expect(at(19), '夜间步行');
    expect(at(22, 59), '夜间步行');
    expect(at(23), '深夜步行');
    expect(at(3), '深夜步行');
  });

  test('dateLabel', () {
    // 2026-12-15 是周二
    expect(dateLabel(DateTime(2026, 12, 15, 18, 12)), '12月15日 周二 · 18:12');
    expect(dateLabel(DateTime(2026, 12, 13, 9, 5)), '12月13日 周日 · 09:05');
  });

  test('千分位与小数', () {
    expect(fmtInt(1309.4), '1,309');
    expect(fmtInt(64163), '64,163');
    expect(fmtInt(999), '999');
    expect(fmtDecimal(1309.4, 1), '1,309.4');
    expect(fmtDecimal(70.2, 1), '70.2');
    expect(fmtDecimal(-1234.5, 1), '-1,234.5');
    expect(fmtKm(4820), '4.82');
    expect(fmtKm(70200, digits: 1), '70.2');
    expect(fmtKm(0), '0.00');
  });

  test('时长格式', () {
    expect(fmtMmSs(3504), '58:24');
    expect(fmtMmSs(6750), '1:52:30');
    expect(fmtMmSs(5), '0:05');
    expect(fmtHm(49560), '13 时 46 分');
    expect(fmtHm(2760), '46 分');
    expect(fmtHm(0), '0 分');
  });
}
