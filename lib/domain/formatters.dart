/// 界面用的格式化函数。纯 Dart，方便测试。
library;

String two(int v) => v.toString().padLeft(2, '0');

const List<String> _weekdays = ['一', '二', '三', '四', '五', '六', '日'];

/// DateTime.weekday（1 = 周一）→ 「周二」
String weekdayZh(int weekday) => '周${_weekdays[(weekday - 1) % 7]}';

/// 给整数部分加千分位。
String _group(String s) {
  final neg = s.startsWith('-');
  final d = neg ? s.substring(1) : s;
  final b = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && (d.length - i) % 3 == 0) b.write(',');
    b.write(d[i]);
  }
  return neg ? '-$b' : b.toString();
}

/// 保留 [digits] 位小数并加千分位：1309.4 → 1,309.4
String fmtDecimal(double v, int digits) {
  final s = v.toStringAsFixed(digits);
  final dot = s.indexOf('.');
  final intPart = dot < 0 ? s : s.substring(0, dot);
  final frac = dot < 0 ? '' : s.substring(dot);
  return '${_group(intPart)}$frac';
}

String fmtInt(num v) => fmtDecimal(v.toDouble(), 0);

/// 米 → 公里文字
String fmtKm(double meters, {int digits = 2}) =>
    fmtDecimal(meters / 1000, digits);

/// 秒 → 3:05 或 1:52:30
String fmtMmSs(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// 秒 → 「13 时 46 分」，不足一小时只写分钟
String fmtHm(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  return h == 0 ? '$m 分' : '$h 时 $m 分';
}

/// 数据库里没有标题字段，按开始时间自动起名。
String sessionTitle(DateTime localStart) {
  final h = localStart.hour;
  if (h >= 5 && h < 9) return '清晨步行';
  if (h >= 9 && h < 12) return '上午步行';
  if (h >= 12 && h < 14) return '午间步行';
  if (h >= 14 && h < 17) return '午后步行';
  if (h >= 17 && h < 19) return '傍晚步行';
  if (h >= 19 && h < 23) return '夜间步行';
  return '深夜步行';
}

/// 12月15日 周二 · 18:12
String dateLabel(DateTime t) =>
    '${t.month}月${t.day}日 ${weekdayZh(t.weekday)} · ${two(t.hour)}:${two(t.minute)}';

/// 速度（km/h）→ 配速，如 `11'07"`（每公里用时）。
/// 速度太慢（几乎没动）、不是有限数，或配速超过 1 小时 / 公里时返回 null。
String? fmtPace(double kmh) {
  if (!kmh.isFinite || kmh < 0.5) return null;
  final seconds = (3600 / kmh).round();
  if (seconds >= 3600) return null;
  return "${seconds ~/ 60}'${two(seconds % 60)}\"";
}
