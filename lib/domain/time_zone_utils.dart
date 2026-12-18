import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _ready = false;

/// 加载时区数据库（只做一次）。
void ensureTimezonesReady() {
  if (_ready) return;
  tzdata.initializeTimeZones();
  _ready = true;
}

/// 手机当前时区对应的 IANA 名称。
///
/// Dart 本身拿不到 IANA 名（只有 JST 这样的缩写），所以这里按「当前 UTC 偏移」推断：
/// - 偏移 +9 小时直接返回 Asia/Tokyo（目标市场是日本）；
/// - 其他偏移返回时区库里第一个偏移相同的地区。
///
/// 记录的时区只用来把「开始时刻」换算成本地日期，同一时刻偏移相同的地区
/// 得到的日期一定一样，所以对统计归属是正确的。
/// 但保存下来的地区名不一定是用户真实所在地。需要精确时再引入 flutter_timezone。
String deviceTimezoneName([DateTime? now]) {
  final n = now ?? DateTime.now();
  final offset = n.timeZoneOffset;
  if (offset == const Duration(hours: 9)) return 'Asia/Tokyo';
  ensureTimezonesReady();
  final instant = n.toUtc();
  for (final loc in tz.timeZoneDatabase.locations.values) {
    if (loc.name.startsWith('Etc/')) continue;
    if (tz.TZDateTime.from(instant, loc).timeZoneOffset == offset) {
      return loc.name;
    }
  }
  return 'UTC';
}

/// UTC 时刻 → 该时区的本地时间（不带时区信息的 DateTime）。
/// 时区名不认识时退回手机本地时间。
DateTime localTimeIn(DateTime utc, String timezone) {
  try {
    ensureTimezonesReady();
    final t = tz.TZDateTime.from(utc.toUtc(), tz.getLocation(timezone));
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  } catch (_) {
    return utc.toLocal();
  }
}
