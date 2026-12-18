import 'package:geolocator/geolocator.dart';

/// 采集精度模式（设计文档第 11 节）。
///
/// 目前只影响定位：采样间隔、定位精度、距离过滤。
/// 文档里「高精度 = 1 秒 + 全部传感器」中的传感器部分（加速度计、气压计、麦克风）
/// 还没有接入，所以高精度和标准的差别暂时只在定位上。
enum WalkSamplingMode {
  /// 省电：5 秒一次
  saver,

  /// 标准：1~2 秒一次。取 1 秒，与接入前的行为完全一致
  standard,

  /// 高精度：1 秒一次，最高精度，不做距离过滤
  precise;

  String get label => switch (this) {
    WalkSamplingMode.saver => '省电模式',
    WalkSamplingMode.standard => '标准模式',
    WalkSamplingMode.precise => '高精度模式',
  };

  /// 记录页底部按钮下方的文字，宽度只有 64，所以高精度不带「模式」。
  String get panelLabel => switch (this) {
    WalkSamplingMode.saver => '省电模式',
    WalkSamplingMode.standard => '标准模式',
    WalkSamplingMode.precise => '高精度',
  };

  String get description => switch (this) {
    WalkSamplingMode.saver => '每 5 秒定位一次，更省电，轨迹点会比较稀。适合长时间慢走',
    WalkSamplingMode.standard => '每秒定位一次，精度和耗电比较均衡（推荐）',
    WalkSamplingMode.precise => '使用最高的定位精度，保留每个定位点，更耗电',
  };

  /// 从保存的字符串还原。不认识的值（空、旧版本留下的）一律回到标准。
  static WalkSamplingMode fromName(String? name) {
    for (final mode in values) {
      if (mode.name == name) return mode;
    }
    return WalkSamplingMode.standard;
  }
}

/// 一个模式对应的定位参数。
class WalkSamplingConfig {
  const WalkSamplingConfig({
    required this.accuracy,
    required this.interval,
    required this.distanceFilter,
  });

  final LocationAccuracy accuracy;

  /// 期望的定位间隔（Android）
  final Duration interval;

  /// 移动不到这个距离（米）就不回调。0 表示不过滤。
  final int distanceFilter;
}

WalkSamplingConfig samplingConfigFor(WalkSamplingMode mode) => switch (mode) {
  // 省电模式仍然用 GPS 级精度（high）：定位精度降到 medium 以下时，
  // 系统可能改用基站 / Wi-Fi 定位，精度常常超过 30 米，
  // 会被「精度大于 30 米丢弃」的规则全部过滤掉，等于没有轨迹。
  // 所以省电靠拉长间隔（5 秒）和加大距离过滤（3 米）来实现。
  WalkSamplingMode.saver => const WalkSamplingConfig(
    accuracy: LocationAccuracy.high,
    interval: Duration(seconds: 5),
    distanceFilter: 3,
  ),
  WalkSamplingMode.standard => const WalkSamplingConfig(
    accuracy: LocationAccuracy.high,
    interval: Duration(seconds: 1),
    distanceFilter: 1,
  ),
  WalkSamplingMode.precise => const WalkSamplingConfig(
    accuracy: LocationAccuracy.best,
    interval: Duration(seconds: 1),
    distanceFilter: 0,
  ),
};

/// 生成 geolocator 的定位设置。
///
/// - Android：带前台服务通知（后台继续定位用）；
/// - iOS：允许后台继续定位，并在状态栏显示蓝色的定位指示。
///   需要 Info.plist 里的 UIBackgroundModes 包含 location，否则系统会直接报错；
///   iOS 没有「定位间隔」可设，省电模式在 iOS 上只靠 3 米的距离过滤省电；
/// - 其他平台：只有精度和距离过滤。
LocationSettings locationSettingsFor(
  WalkSamplingMode mode, {
  required bool android,
  bool ios = false,
}) {
  final config = samplingConfigFor(mode);
  if (!android && ios) {
    return AppleSettings(
      accuracy: config.accuracy,
      distanceFilter: config.distanceFilter,
      // 告诉系统这是运动类定位，系统会按步行、跑步的特点优化
      activityType: ActivityType.fitness,
      // 默认 iOS 会在「看起来没在动」时自动暂停定位，而且不会自己恢复。
      // 步行中等红灯、休息都可能触发，所以关掉
      pauseLocationUpdatesAutomatically: false,
      // 切到后台时状态栏显示蓝色指示，用户知道还在记录，也能点它回到 App
      showBackgroundLocationIndicator: true,
      allowBackgroundLocationUpdates: true,
    );
  }
  if (!android) {
    return LocationSettings(
      accuracy: config.accuracy,
      distanceFilter: config.distanceFilter,
    );
  }
  return AndroidSettings(
    accuracy: config.accuracy,
    distanceFilter: config.distanceFilter,
    intervalDuration: config.interval,
    foregroundNotificationConfig: const ForegroundNotificationConfig(
      notificationTitle: '步行记录正在记录',
      notificationText: '正在获取位置并绘制本次步行轨迹',
      notificationChannelName: '步行记录',
      enableWakeLock: true,
      setOngoing: true,
    ),
  );
}
