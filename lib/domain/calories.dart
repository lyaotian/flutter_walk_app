/// 卡路里估算（设计文档第 5 节，MET 法）：kcal = MET × 体重(kg) × 时间(小时)。
///
/// 数据库不含公式，由这里算好后再传给 Repository。
/// MET 数值参考 Compendium of Physical Activities，是初始值，上线前需按最新版核对。
library;

/// 没有用户资料（首次引导还没做）时使用的体重，单位 kg。
const double kDefaultWeightKg = 60;

/// 步行速度（km/h）对应的 MET。
double metForWalkingKmh(double kmh) {
  if (kmh < 3.2) return 2.5;
  if (kmh < 4.0) return 2.8;
  if (kmh < 4.8) return 3.0;
  if (kmh < 5.6) return 3.5;
  if (kmh < 6.4) return 4.3;
  if (kmh < 7.2) return 5.0;
  return 7.0;
}

/// 按「平均速度」估算整次步行的卡路里。
///
/// 简化：整次记录用同一个 MET。分段（步行 / 跑步 / 静止）的精细计算要等
/// 加速度计步态判断接入后再做。
double estimateWalkingKcal({
  required double avgSpeedKmh,
  required int movingSeconds,
  required double weightKg,
}) {
  if (movingSeconds <= 0 || weightKg <= 0) return 0;
  if (!avgSpeedKmh.isFinite || avgSpeedKmh <= 0) return 0;
  return metForWalkingKmh(avgSpeedKmh) * weightKg * movingSeconds / 3600;
}
