/// 首次引导的步骤和文案。纯 Dart，方便测试。
///
/// 规则（设计文档第 10 节）：每项权限在使用前说明用途；拒绝后功能降级而非无法使用，
/// 所以每一项都写清楚「拒绝后少了什么」。
library;

import '../domain/calories.dart';
import '../domain/profile_form.dart';
import '../location/location_permission.dart';

enum OnboardingStep { permissions, weight, battery }

/// Android 三步；iOS 没有电池白名单这一步。
List<OnboardingStep> onboardingSteps({required bool android}) => [
  OnboardingStep.permissions,
  OnboardingStep.weight,
  if (android) OnboardingStep.battery,
];

enum OnboardingPermissionKind { location, motion, microphone, notification }

class OnboardingPermissionItem {
  const OnboardingPermissionItem({
    required this.kind,
    required this.title,
    required this.purpose,
    required this.ifDenied,
    this.tag,
    this.planned = false,
  });

  final OnboardingPermissionKind kind;
  final String title;

  /// 「必需」「可选 · 默认关」之类的标签
  final String? tag;

  /// 用来做什么
  final String purpose;

  /// 拒绝之后少了什么
  final String ifDenied;

  /// 对应的功能还没上线，现在不会请求这个权限
  final bool planned;

  /// 界面上显示的一段说明：用途 + 拒绝后少了什么
  String get description => '$purpose$ifDenied';
}

List<OnboardingPermissionItem> onboardingPermissionItems({
  required bool android,
}) => [
  OnboardingPermissionItem(
    kind: OnboardingPermissionKind.location,
    title: '位置（含后台）',
    tag: '必需',
    purpose: android
        ? '绘制轨迹。锁屏或切到其他 App 时继续记录，通知栏会显示一条常驻通知。'
        : '绘制轨迹。锁屏或切到其他 App 时继续记录，状态栏会显示蓝色的定位指示。',
    ifDenied: '拒绝后无法记录轨迹，历史和统计照常可以查看。',
  ),
  const OnboardingPermissionItem(
    kind: OnboardingPermissionKind.motion,
    title: '运动与健身',
    tag: '后续版本',
    purpose: '计步和步频。',
    ifDenied: '拒绝后不显示步数。这项功能还没上线，现在不会请求。',
    planned: true,
  ),
  const OnboardingPermissionItem(
    kind: OnboardingPermissionKind.microphone,
    title: '麦克风',
    tag: '可选 · 默认关',
    purpose: '只计算环境分贝，不录音、不保存任何音频。',
    ifDenied: '可以以后在设置里开启。噪音采集还没上线，现在不会请求。',
    planned: true,
  ),
  if (android)
    const OnboardingPermissionItem(
      kind: OnboardingPermissionKind.notification,
      title: '通知',
      purpose: '在通知栏显示正在记录的状态。',
      ifDenied: '拒绝后照样能记录，第一次开始记录时才会请求。',
    ),
];

/// 第一步主按钮的文字。
String locationActionLabel(WalkLocationStatus? status) => switch (status) {
  WalkLocationStatus.always || WalkLocationStatus.whileInUse => '下一步',
  WalkLocationStatus.permanentlyDenied => '去系统设置',
  WalkLocationStatus.serviceOff => '打开定位服务',
  WalkLocationStatus.denied || null => '授予位置权限',
};

/// 没有资料时刻度尺的起始值。
const double kOnboardingDefaultWeightKg = kDefaultWeightKg;

/// 刻度尺上的体重：限制在合法范围内，保留一位小数。
double clampWeightKg(double v) {
  if (!v.isFinite) return kOnboardingDefaultWeightKg;
  final c = v < kMinWeightKg ? kMinWeightKg : (v > kMaxWeightKg ? kMaxWeightKg : v);
  return round1(c);
}

/// 68 → 68.0，68.46 → 68.5
String fmtWeightKg(double v) => clampWeightKg(v).toStringAsFixed(1);
