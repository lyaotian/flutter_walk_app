/// 个人资料表单：解析、校验、保存前的整理。纯 Dart，方便测试。
library;

import '../data/models.dart';

const double kMinWeightKg = 20;
const double kMaxWeightKg = 300;
const double kMinHeightCm = 80;
const double kMaxHeightCm = 250;
const int kMinAge = 5;
const int kMaxAge = 120;

/// 把全角数字、全角句点、逗号小数统一成普通写法。
/// 日语和中文输入法常会输入全角数字。
String _normalize(String text) {
  final b = StringBuffer();
  for (final r in text.trim().runes) {
    if (r >= 0xFF10 && r <= 0xFF19) {
      b.writeCharCode(r - 0xFF10 + 0x30);
    } else if (r == 0xFF0E || r == 0x2C || r == 0xFF0C) {
      b.write('.');
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

/// 解析小数。空串、非数字、NaN、无穷大都返回 null。
double? parseNumber(String text) {
  final t = _normalize(text);
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || !v.isFinite) return null;
  return v;
}

/// 解析整数。带小数点的返回 null。
int? parseInteger(String text) {
  final t = _normalize(text);
  if (t.isEmpty) return null;
  return int.tryParse(t);
}

bool _isBlank(String text) => _normalize(text).isEmpty;

/// 体重：必填。返回错误提示，没有错误返回 null。
String? validateWeight(String text) {
  if (_isBlank(text)) return '请填写体重';
  final v = parseNumber(text);
  if (v == null) return '请输入数字';
  if (v < kMinWeightKg || v > kMaxWeightKg) {
    return '体重应在 ${kMinWeightKg.round()}–${kMaxWeightKg.round()} kg 之间';
  }
  return null;
}

/// 身高：选填，留空视为没有填写。
String? validateHeight(String text) {
  if (_isBlank(text)) return null;
  final v = parseNumber(text);
  if (v == null) return '请输入数字';
  if (v < kMinHeightCm || v > kMaxHeightCm) {
    return '身高应在 ${kMinHeightCm.round()}–${kMaxHeightCm.round()} cm 之间';
  }
  return null;
}

/// 年龄：选填，必须是整数。
String? validateAge(String text) {
  if (_isBlank(text)) return null;
  final v = parseInteger(text);
  if (v == null) return '请输入整数';
  if (v < kMinAge || v > kMaxAge) return '年龄应在 $kMinAge–$kMaxAge 岁之间';
  return null;
}

/// 保留一位小数。
double round1(double v) => (v * 10).round() / 10;

/// 68 → 68，68.5 → 68.5。
String fmtNumber1(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

String sexLabel(Sex? sex) => switch (sex) {
  Sex.male => '男',
  Sex.female => '女',
  Sex.undisclosed => '不透露',
  null => '—',
};

/// 用表单里的值生成要保存的资料。
///
/// 不用 copyWith：copyWith 传 null 表示「不改」，而用户清空身高、年龄、性别时
/// 需要真的清掉。单位、噪音、气温、自动判断等设置原样保留。
UserProfileData applyProfileEdit(
  UserProfileData? current, {
  required double weightKg,
  double? heightCm,
  int? age,
  Sex? sex,
}) => UserProfileData(
  weightKg: round1(weightKg),
  heightCm: heightCm == null ? null : round1(heightCm),
  age: age,
  sex: sex,
  unitSystem: current?.unitSystem ?? UnitSystem.metric,
  noiseEnabled: current?.noiseEnabled ?? false,
  temperatureEnabled: current?.temperatureEnabled ?? true,
  autoGaitEnabled: current?.autoGaitEnabled ?? true,
  splitAtMidnight: current?.splitAtMidnight ?? false,
);
