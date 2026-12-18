// walk_theme.dart
// 步行记录 App · Material 3 设计规范（浅色方案）
// 由 tokens.json 同一份数据生成，源自高保真界面 v0.2。
//
// 要求：Flutter 3.27 及以上（使用 CardThemeData / DialogThemeData / Color.withValues）。
// 字体：在 pubspec.yaml 中打包 RobotoFlex（可变字体）、NotoSansJP、NotoSansSC，
//       或改用 google_fonts 包后替换 WalkType 里的 family 名。
//
// 用法：
//   MaterialApp(theme: buildWalkTheme(), ...)
//   final p = context.walk;           // 取自定义色板
//   Text('4.82', style: WalkType.metricXL.copyWith(color: cs.onSurface));

import 'package:material_ui/material_ui.dart';

/// 颜色
abstract final class WalkColors {
  static const Color seed = Color(0xFF4C8C5A);

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3B6939),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFBCF0B4), // 大 FAB（开始/暂停）、步行状态底色
    onPrimaryContainer: Color(0xFF002204),
    secondary: Color(0xFF52634F), // 界面中未直接使用，按 M3 色调补齐
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD5E8CF), // 导航选中指示、选中 Chip、分段按钮
    onSecondaryContainer: Color(0xFF101F10),
    tertiary: Color(0xFF38656A), // 跑步、卡路里曲线、海拔着色
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFBCEBF0), // 跑步状态底色、「已恢复」标签
    onTertiaryContainer: Color(0xFF002023),
    error: Color(0xFFBA1A1A), // 结束、删除、隐私区域
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6), // 记录中状态、结束按钮
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF8FBF1),
    onSurface: Color(0xFF191D17),
    onSurfaceVariant: Color(0xFF424940),
    surfaceContainerLowest: Color(0xFFFFFFFF), // 记录页浮层、指标卡
    surfaceContainerLow: Color(0xFFF2F5EB), // 底部面板、历史卡片
    surfaceContainer: Color(0xFFECEFE6), // 底部导航栏
    surfaceContainerHigh: Color(0xFFE6E9E0), // 对话框、搜索栏
    surfaceContainerHighest: Color(0xFFE1E4DA), // 暂停状态、次要按钮
    outline: Color(0xFF72796F),
    outlineVariant: Color(0xFFC2C8BD), // 分隔线、静止段
    inverseSurface: Color(0xFF2E322C), // Snackbar、图表提示框
    onInverseSurface: Color(0xFFEFF2E8),
    inversePrimary: Color(0xFFA1D399), // Snackbar 按钮
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFF3B6939),
  );
}

/// 色板之外的业务颜色：步态、记录状态、地图、图表、热度、着色渐变
@immutable
class WalkPalette extends ThemeExtension<WalkPalette> {
  const WalkPalette({
    required this.gaitWalk,
    required this.gaitRun,
    required this.gaitIdle,
    required this.gaitWalkContainer,
    required this.onGaitWalkContainer,
    required this.gaitRunContainer,
    required this.onGaitRunContainer,
    required this.gaitIdleContainer,
    required this.onGaitIdleContainer,
    required this.recording,
    required this.onRecording,
    required this.recordingDot,
    required this.paused,
    required this.onPaused,
    required this.pausedDot,
    required this.track,
    required this.trackCasing,
    required this.trackEnd,
    required this.accuracyFill,
    required this.accuracyStroke,
    required this.privacyZoneFill,
    required this.privacyZoneStroke,
    required this.mapLand,
    required this.mapBlock,
    required this.mapPark,
    required this.mapWater,
    required this.mapRoad,
    required this.mapRoadMajorCasing,
    required this.mapLabel,
    required this.mapLabelPark,
    required this.mapLabelWater,
    required this.chartHighlight,
    required this.chartMuted,
    required this.chartInProgress,
    required this.chartSecondary,
    required this.chartGrid,
    required this.heat,
    required this.onHeat,
    required this.speedRamp,
    required this.elevationRamp,
  });

  /// 步行：分段条、图例
  final Color gaitWalk;

  /// 跑步
  final Color gaitRun;

  /// 静止
  final Color gaitIdle;

  /// 记录页状态 Chip、历史标签
  final Color gaitWalkContainer;
  final Color onGaitWalkContainer;
  final Color gaitRunContainer;
  final Color onGaitRunContainer;
  final Color gaitIdleContainer;
  final Color onGaitIdleContainer;

  /// 记录中状态底色
  final Color recording;
  final Color onRecording;

  /// 闪烁圆点 1.4 s
  final Color recordingDot;
  final Color paused;
  final Color onPaused;
  final Color pausedDot;

  /// 实时与回放轨迹（单色时）
  final Color track;

  /// 轨迹白色描边
  final Color trackCasing;
  final Color trackEnd;

  /// 定位精度圈 13%
  final Color accuracyFill;

  /// 28%
  final Color accuracyStroke;

  /// 隐私区域 14%
  final Color privacyZoneFill;

  /// 虚线 6/4
  final Color privacyZoneStroke;

  /// 自定义底图样式（MapLibre）
  final Color mapLand;
  final Color mapBlock;
  final Color mapPark;
  final Color mapWater;
  final Color mapRoad;
  final Color mapRoadMajorCasing;
  final Color mapLabel;
  final Color mapLabelPark;
  final Color mapLabelWater;

  /// 每张图只强调一个值：当前小时 / 今天 / 最多的月份
  final Color chartHighlight;

  /// 其余柱子
  final Color chartMuted;

  /// 未结束的周期（如本月）
  final Color chartInProgress;

  /// 卡路里折线
  final Color chartSecondary;

  /// 网格线 8%
  final Color chartGrid;

  /// 月历热度 0~4 级，阈值：0 / <3.5 / <5.5 / <7.5 / ≥7.5 km
  final List<Color> heat;

  /// 对应格子里的日期文字颜色
  final List<Color> onHeat;

  /// 轨迹按速度着色：慢→快，范围取本次记录的最小/最大值
  final List<Color> speedRamp;

  /// 轨迹按海拔着色：低→高
  final List<Color> elevationRamp;

  static const WalkPalette light = WalkPalette(
    gaitWalk: Color(0xFF3B6939),
    gaitRun: Color(0xFF38656A),
    gaitIdle: Color(0xFFC2C8BD),
    gaitWalkContainer: Color(0xFFBCF0B4),
    onGaitWalkContainer: Color(0xFF002204),
    gaitRunContainer: Color(0xFFBCEBF0),
    onGaitRunContainer: Color(0xFF002023),
    gaitIdleContainer: Color(0xFFE1E4DA),
    onGaitIdleContainer: Color(0xFF424940),
    recording: Color(0xFFFFDAD6),
    onRecording: Color(0xFF410002),
    recordingDot: Color(0xFFBA1A1A),
    paused: Color(0xFFE1E4DA),
    onPaused: Color(0xFF424940),
    pausedDot: Color(0xFF72796F),
    track: Color(0xFF3B6939),
    trackCasing: Color(0xFFFFFFFF),
    trackEnd: Color(0xFF38656A),
    accuracyFill: Color(0x213B6939),
    accuracyStroke: Color(0x473B6939),
    privacyZoneFill: Color(0x24BA1A1A),
    privacyZoneStroke: Color(0xFFBA1A1A),
    mapLand: Color(0xFFE6EBE0),
    mapBlock: Color(0xFFDAE0D2),
    mapPark: Color(0xFFC7E0BB),
    mapWater: Color(0xFFB4D4DC),
    mapRoad: Color(0xFFFFFFFF),
    mapRoadMajorCasing: Color(0xFFD2D8CB),
    mapLabel: Color(0xFF6B7468),
    mapLabelPark: Color(0xFF4C7746),
    mapLabelWater: Color(0xFF5E8792),
    chartHighlight: Color(0xFF3B6939),
    chartMuted: Color(0xFFA9C9A1),
    chartInProgress: Color(0xFFD9DED4),
    chartSecondary: Color(0xFF38656A),
    chartGrid: Color(0x14191D17),
    heat: <Color>[
      Color(0xFFE6E9E0),
      Color(0xFFDDEBD6),
      Color(0xFFB5D3AB),
      Color(0xFF7FAF76),
      Color(0xFF3B6939),
    ],
    onHeat: <Color>[
      Color(0xFF424940),
      Color(0xFF1F3A1E),
      Color(0xFF1F3A1E),
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
    ],
    speedRamp: <Color>[Color(0xFF93C46C), Color(0xFF3B6939), Color(0xFF173F44)],
    elevationRamp: <Color>[
      Color(0xFF9FD0D6),
      Color(0xFF38656A),
      Color(0xFF0D2F33),
    ],
  );

  /// 月历热度等级：0 = 当天没走，4 = 7.5 km 及以上
  int heatLevel(double km) => km <= 0
      ? 0
      : km < 3.5
      ? 1
      : km < 5.5
      ? 2
      : km < 7.5
      ? 3
      : 4;

  @override
  WalkPalette copyWith({
    Color? gaitWalk,
    Color? gaitRun,
    Color? gaitIdle,
    Color? gaitWalkContainer,
    Color? onGaitWalkContainer,
    Color? gaitRunContainer,
    Color? onGaitRunContainer,
    Color? gaitIdleContainer,
    Color? onGaitIdleContainer,
    Color? recording,
    Color? onRecording,
    Color? recordingDot,
    Color? paused,
    Color? onPaused,
    Color? pausedDot,
    Color? track,
    Color? trackCasing,
    Color? trackEnd,
    Color? accuracyFill,
    Color? accuracyStroke,
    Color? privacyZoneFill,
    Color? privacyZoneStroke,
    Color? mapLand,
    Color? mapBlock,
    Color? mapPark,
    Color? mapWater,
    Color? mapRoad,
    Color? mapRoadMajorCasing,
    Color? mapLabel,
    Color? mapLabelPark,
    Color? mapLabelWater,
    Color? chartHighlight,
    Color? chartMuted,
    Color? chartInProgress,
    Color? chartSecondary,
    Color? chartGrid,
    List<Color>? heat,
    List<Color>? onHeat,
    List<Color>? speedRamp,
    List<Color>? elevationRamp,
  }) {
    return WalkPalette(
      gaitWalk: gaitWalk ?? this.gaitWalk,
      gaitRun: gaitRun ?? this.gaitRun,
      gaitIdle: gaitIdle ?? this.gaitIdle,
      gaitWalkContainer: gaitWalkContainer ?? this.gaitWalkContainer,
      onGaitWalkContainer: onGaitWalkContainer ?? this.onGaitWalkContainer,
      gaitRunContainer: gaitRunContainer ?? this.gaitRunContainer,
      onGaitRunContainer: onGaitRunContainer ?? this.onGaitRunContainer,
      gaitIdleContainer: gaitIdleContainer ?? this.gaitIdleContainer,
      onGaitIdleContainer: onGaitIdleContainer ?? this.onGaitIdleContainer,
      recording: recording ?? this.recording,
      onRecording: onRecording ?? this.onRecording,
      recordingDot: recordingDot ?? this.recordingDot,
      paused: paused ?? this.paused,
      onPaused: onPaused ?? this.onPaused,
      pausedDot: pausedDot ?? this.pausedDot,
      track: track ?? this.track,
      trackCasing: trackCasing ?? this.trackCasing,
      trackEnd: trackEnd ?? this.trackEnd,
      accuracyFill: accuracyFill ?? this.accuracyFill,
      accuracyStroke: accuracyStroke ?? this.accuracyStroke,
      privacyZoneFill: privacyZoneFill ?? this.privacyZoneFill,
      privacyZoneStroke: privacyZoneStroke ?? this.privacyZoneStroke,
      mapLand: mapLand ?? this.mapLand,
      mapBlock: mapBlock ?? this.mapBlock,
      mapPark: mapPark ?? this.mapPark,
      mapWater: mapWater ?? this.mapWater,
      mapRoad: mapRoad ?? this.mapRoad,
      mapRoadMajorCasing: mapRoadMajorCasing ?? this.mapRoadMajorCasing,
      mapLabel: mapLabel ?? this.mapLabel,
      mapLabelPark: mapLabelPark ?? this.mapLabelPark,
      mapLabelWater: mapLabelWater ?? this.mapLabelWater,
      chartHighlight: chartHighlight ?? this.chartHighlight,
      chartMuted: chartMuted ?? this.chartMuted,
      chartInProgress: chartInProgress ?? this.chartInProgress,
      chartSecondary: chartSecondary ?? this.chartSecondary,
      chartGrid: chartGrid ?? this.chartGrid,
      heat: heat ?? this.heat,
      onHeat: onHeat ?? this.onHeat,
      speedRamp: speedRamp ?? this.speedRamp,
      elevationRamp: elevationRamp ?? this.elevationRamp,
    );
  }

  @override
  WalkPalette lerp(covariant ThemeExtension<WalkPalette>? other, double t) {
    if (other is! WalkPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> ll(List<Color> a, List<Color> b) => a.length == b.length
        ? List<Color>.generate(a.length, (i) => l(a[i], b[i]))
        : (t < 0.5 ? a : b);
    return WalkPalette(
      gaitWalk: l(gaitWalk, other.gaitWalk),
      gaitRun: l(gaitRun, other.gaitRun),
      gaitIdle: l(gaitIdle, other.gaitIdle),
      gaitWalkContainer: l(gaitWalkContainer, other.gaitWalkContainer),
      onGaitWalkContainer: l(onGaitWalkContainer, other.onGaitWalkContainer),
      gaitRunContainer: l(gaitRunContainer, other.gaitRunContainer),
      onGaitRunContainer: l(onGaitRunContainer, other.onGaitRunContainer),
      gaitIdleContainer: l(gaitIdleContainer, other.gaitIdleContainer),
      onGaitIdleContainer: l(onGaitIdleContainer, other.onGaitIdleContainer),
      recording: l(recording, other.recording),
      onRecording: l(onRecording, other.onRecording),
      recordingDot: l(recordingDot, other.recordingDot),
      paused: l(paused, other.paused),
      onPaused: l(onPaused, other.onPaused),
      pausedDot: l(pausedDot, other.pausedDot),
      track: l(track, other.track),
      trackCasing: l(trackCasing, other.trackCasing),
      trackEnd: l(trackEnd, other.trackEnd),
      accuracyFill: l(accuracyFill, other.accuracyFill),
      accuracyStroke: l(accuracyStroke, other.accuracyStroke),
      privacyZoneFill: l(privacyZoneFill, other.privacyZoneFill),
      privacyZoneStroke: l(privacyZoneStroke, other.privacyZoneStroke),
      mapLand: l(mapLand, other.mapLand),
      mapBlock: l(mapBlock, other.mapBlock),
      mapPark: l(mapPark, other.mapPark),
      mapWater: l(mapWater, other.mapWater),
      mapRoad: l(mapRoad, other.mapRoad),
      mapRoadMajorCasing: l(mapRoadMajorCasing, other.mapRoadMajorCasing),
      mapLabel: l(mapLabel, other.mapLabel),
      mapLabelPark: l(mapLabelPark, other.mapLabelPark),
      mapLabelWater: l(mapLabelWater, other.mapLabelWater),
      chartHighlight: l(chartHighlight, other.chartHighlight),
      chartMuted: l(chartMuted, other.chartMuted),
      chartInProgress: l(chartInProgress, other.chartInProgress),
      chartSecondary: l(chartSecondary, other.chartSecondary),
      chartGrid: l(chartGrid, other.chartGrid),
      heat: ll(heat, other.heat),
      onHeat: ll(onHeat, other.onHeat),
      speedRamp: ll(speedRamp, other.speedRamp),
      elevationRamp: ll(elevationRamp, other.elevationRamp),
    );
  }
}

extension WalkThemeX on BuildContext {
  WalkPalette get walk => Theme.of(this).extension<WalkPalette>()!;
}

/// 字体与字号。普通文字用 M3 默认字号表；读数用 metric* 系列（等宽数字 + 光学尺寸）。
abstract final class WalkType {
  static const String latin = 'RobotoFlex';

  /// 日本市场把 NotoSansJP 放在第一位；简体中文界面可换成 NotoSansSC 优先。
  static const List<String> cjkFallback = <String>['NotoSansJP', 'NotoSansSC'];

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextTheme _scale = TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      height: 64 / 57,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      height: 52 / 45,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      height: 44 / 36,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );

  static TextTheme textTheme(ColorScheme c) => _scale.apply(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    bodyColor: c.onSurface,
    displayColor: c.onSurface,
  );

  /// 引导页体重读数
  static const TextStyle metricXXL = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 80,
    height: 1.0,
    fontWeight: FontWeight.w500,
    letterSpacing: -3.2,
    fontFeatures: _tabular,
    fontVariations: <FontVariation>[
      FontVariation('opsz', 144),
      FontVariation('wght', 500),
    ],
  );

  /// 记录页距离
  static const TextStyle metricXL = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 68,
    height: 1.0,
    fontWeight: FontWeight.w500,
    letterSpacing: -2.38,
    fontFeatures: _tabular,
    fontVariations: <FontVariation>[
      FontVariation('opsz', 144),
      FontVariation('wght', 500),
    ],
  );

  /// 统计页大数字
  static const TextStyle metricL = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 60,
    height: 1.05,
    fontWeight: FontWeight.w500,
    letterSpacing: -2.1,
    fontFeatures: _tabular,
    fontVariations: <FontVariation>[
      FontVariation('opsz', 144),
      FontVariation('wght', 500),
    ],
  );

  /// 详情页距离
  static const TextStyle metricM = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 28,
    height: 1.0,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.28,
    fontFeatures: _tabular,
    fontVariations: <FontVariation>[
      FontVariation('opsz', 28),
      FontVariation('wght', 500),
    ],
  );

  /// 指标卡数值、浮层三项（界面中 22 归入此档）
  static const TextStyle metricS = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.24,
    fontFeatures: _tabular,
    fontVariations: <FontVariation>[
      FontVariation('opsz', 24),
      FontVariation('wght', 500),
    ],
  );

  /// 汇总格、紧凑浮层（界面中 19~20 归入此档）
  static const TextStyle metricXS = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    fontFeatures: _tabular,
    fontVariations: <FontVariation>[
      FontVariation('opsz', 20),
      FontVariation('wght', 500),
    ],
  );

  /// 大号读数后面的单位（km、kcal），配 onSurfaceVariant 使用
  static const TextStyle metricUnit = TextStyle(
    fontFamily: latin,
    fontFamilyFallback: cjkFallback,
    fontSize: 20,
    height: 1.0,
    fontWeight: FontWeight.w400,
  );
}

/// 间距（dp）
abstract final class WalkSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// 页面左右边距
  static const double pageGutter = 16;

  /// 列表文字、分组标题的左边距
  static const double listInset = 20;
}

/// 圆角（dp）
abstract final class WalkRadius {
  /// 输入框、Snackbar
  static const double xs = 4;

  /// Chip、月历格、分段条
  static const double sm = 8;

  /// 缩略轨迹、对话框图标区、地图图例
  static const double md = 12;

  /// 卡片、指标卡、标准 FAB、地图按钮
  static const double lg = 16;

  /// 资料卡、隐私区域地图
  static const double xl = 20;

  /// 底部面板、对话框、记录浮层、大 FAB
  static const double xxl = 28;

  /// 按钮、状态 Chip、继续按钮
  static const double full = 999;
}

/// 尺寸（dp）
abstract final class WalkSize {
  /// 最小点击区域
  static const double touchTarget = 48;
  static const double icon = 24;

  /// Chip 与按钮内图标
  static const double iconSmall = 18;

  /// 不含系统手势区
  static const double navBar = 80;

  /// 开始 / 暂停
  static const double fabLarge = 96;

  /// 结束、锁定等侧按钮
  static const double fabStandard = 56;

  /// 定位、图层
  static const double mapFab = 48;
  static const double button = 40;
  static const double chip = 32;
  static const double listItem = 56;
  static const double searchBar = 56;
  static const double appBar = 64;

  /// 历史卡片缩略轨迹
  static const double historyThumb = 76;

  /// 详情页分段条高度
  static const double gaitBar = 28;

  /// 轨迹线宽
  static const double trackWidth = 5;

  /// 描边总宽
  static const double trackCasingWidth = 9;

  /// 当前位置点直径（含 3 白边）
  static const double locationDot = 16;
  static const double accuracyRadiusMin = 20;

  /// 隐私区域默认半径，单位 m（非 dp）
  static const double privacyRadiusDefault = 200;
}

/// 阴影层级（Material elevation 值）
abstract final class WalkElevation {
  /// 搜索栏、地图上的 Chip 与按钮
  static const double level1 = 1;

  /// 记录页浮层
  static const double level2 = 3;

  /// 大 FAB
  static const double level3 = 6;

  /// 卡片、面板（靠色阶区分层级）
  static const double level0 = 0;
}

/// 动效。系统开启减少动态效果（MediaQuery.disableAnimations）时，关闭位置脉冲与圆点闪烁。
abstract final class WalkMotion {
  /// 开关、Chip 选中
  static const Duration short = Duration(milliseconds: 200);

  /// FAB 方形↔圆形变形
  static const Duration medium = Duration(milliseconds: 250);

  /// 图表入场
  static const Duration chart = Duration(milliseconds: 500);

  /// 记录中圆点闪烁周期
  static const Duration recBlink = Duration(milliseconds: 1400);

  /// 当前位置脉冲周期
  static const Duration locationPulse = Duration(milliseconds: 2200);
  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);
  static const Curve emphasizedAccelerate = Cubic(0.3, 0.0, 0.8, 0.15);
}

/// 组装 ThemeData
ThemeData buildWalkTheme() {
  const ColorScheme c = WalkColors.light;
  final TextTheme text = WalkType.textTheme(c);

  return ThemeData(
    useMaterial3: true,
    colorScheme: c,
    textTheme: text,
    fontFamily: WalkType.latin,
    fontFamilyFallback: WalkType.cjkFallback,
    scaffoldBackgroundColor: c.surface,
    extensions: const <ThemeExtension<dynamic>>[WalkPalette.light],

    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.onSurface,
      elevation: 0,
      scrolledUnderElevation: 3,
      toolbarHeight: WalkSize.appBar,
      titleTextStyle: text.titleLarge,
    ),

    // 底部导航：记录 / 历史 / 统计
    navigationBarTheme: NavigationBarThemeData(
      height: WalkSize.navBar,
      backgroundColor: c.surfaceContainer,
      indicatorColor: c.secondaryContainer,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium!.copyWith(
          color: s.contains(WidgetState.selected)
              ? c.onSurface
              : c.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: WalkSize.icon,
          color: s.contains(WidgetState.selected)
              ? c.onSecondaryContainer
              : c.onSurfaceVariant,
        ),
      ),
    ),

    // 大 FAB = 开始 / 暂停；暂停后改为圆形「继续」需在组件里用 AnimatedContainer 实现
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.primaryContainer,
      foregroundColor: c.onPrimaryContainer,
      elevation: WalkElevation.level3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WalkRadius.lg),
      ),
      largeSizeConstraints: const BoxConstraints.tightFor(
        width: WalkSize.fabLarge,
        height: WalkSize.fabLarge,
      ),
      // 大 FAB 图标为 40 dp：在 Icon(size: 40) 上设置
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, WalkSize.button),
        shape: const StadiumBorder(),
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, WalkSize.button),
        shape: const StadiumBorder(),
        side: BorderSide(color: c.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, WalkSize.button),
        shape: const StadiumBorder(),
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: c.secondaryContainer,
        selectedForegroundColor: c.onSecondaryContainer,
        side: BorderSide(color: c.outline),
      ),
    ),

    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WalkRadius.sm),
      ),
      side: BorderSide(color: c.outlineVariant),
      selectedColor: c.secondaryContainer,
      labelStyle: text.labelLarge?.copyWith(color: c.onSurfaceVariant),
      secondaryLabelStyle: text.labelLarge?.copyWith(
        color: c.onSecondaryContainer,
      ),
      iconTheme: const IconThemeData(size: WalkSize.iconSmall),
      padding: const EdgeInsets.symmetric(horizontal: WalkSpace.s),
    ),

    cardTheme: CardThemeData(
      color: c.surfaceContainerLow,
      elevation: WalkElevation.level0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WalkRadius.lg),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WalkRadius.xxl),
      ),
      titleTextStyle: text.headlineSmall?.copyWith(color: c.onSurface),
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceContainerLow,
      showDragHandle: true,
      dragHandleColor: c.onSurfaceVariant.withValues(alpha: 0.4),
      dragHandleSize: const Size(32, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WalkRadius.xxl),
        ),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.inverseSurface,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onInverseSurface),
      actionTextColor: c.inversePrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WalkRadius.xs),
      ),
    ),

    listTileTheme: ListTileThemeData(
      minTileHeight: WalkSize.listItem,
      contentPadding: const EdgeInsets.symmetric(horizontal: WalkSpace.l),
      iconColor: c.onSurfaceVariant,
      titleTextStyle: text.bodyLarge,
      subtitleTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
    ),

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(WalkRadius.xs),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(WalkRadius.xs),
        borderSide: BorderSide(color: c.outline),
      ),
    ),

    dividerTheme: DividerThemeData(
      color: c.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      thumbColor: c.primary,
      inactiveTrackColor: c.surfaceContainerHighest,
    ),
  );
}
