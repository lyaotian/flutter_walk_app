# 步行记录 App · Flutter UI 组件

> 这份是早期 `lib/ui/` 组件库的说明，从根目录 README 移到这里保留。其中「Android 实时记录」一节已过时：现在轨迹会写入本地数据库。

放进主 App 的 `lib/ui/` 目录。纯 UI，无业务逻辑，无地图 / 定位 / 图表依赖。

## 环境

- Flutter 3.27 及以上（用到 `CardThemeData`、`DialogThemeData`、`Color.withValues`、`WidgetStateProperty`）
- 额外依赖：无
- 字体：在 `pubspec.yaml` 打包 `RobotoFlex`（可变字体）、`NotoSansJP`、`NotoSansSC`

```yaml
flutter:
  fonts:
    - family: RobotoFlex
      fonts:
        - asset: assets/fonts/RobotoFlex-VariableFont.ttf
    - family: NotoSansJP
      fonts:
        - asset: assets/fonts/NotoSansJP-VariableFont_wght.ttf
    - family: NotoSansSC
      fonts:
        - asset: assets/fonts/NotoSansSC-VariableFont_wght.ttf
```

## 使用

```dart
import 'package:你的包名/ui/components/components.dart';

MaterialApp(theme: buildWalkTheme(), home: ...);

// 取业务色板
final p = context.walk;           // WalkPalette
```

## Android 实时记录

主 App 使用 `geolocator` 获取 GPS，并用 MapLibre / OpenFreeMap 显示实时位置和轨迹。Android 定位权限及前台定位服务权限已在 `android/app/src/main/AndroidManifest.xml` 声明；地图底图需要网络。本版本轨迹仅保存在运行内存中，结束后不会写入历史或数据库。

## 目录

```
lib/ui/
├── theme/walk_theme.dart          颜色、字体、间距、圆角、尺寸、动效、ThemeData
├── components/
│   ├── components.dart            统一出口
│   ├── metric.dart                WalkMetric / WalkMetricRow / WalkMetricTile / WalkMiniBars / WalkStatCell / WalkStatGrid
│   ├── chips.dart                 WalkGait / WalkGaitChip / WalkRecordStatusChip / WalkTypeTag / WalkBadge / WalkMapChip
│   ├── record_controls.dart       WalkRecordFab / WalkSideButton / WalkRecordOverlay / WalkControlPanel
│   ├── gait_bar.dart              WalkGaitBar / WalkGaitLegend / WalkSegmentEditor（分段条，自绘）
│   ├── heat_calendar.dart         WalkHeatCalendar（月历热度，自绘）
│   ├── bar_chart.dart             WalkBarChart（日/月/年柱状图，自绘）
│   ├── list_items.dart            WalkHistoryCard / WalkGroupHeader / WalkSettingsSection / WalkSettingsTile
│   ├── dialogs.dart               showEndRecordingDialog / showTooShortDialog / showRecoverDialog / WalkSnack
│   └── navigation.dart            WalkNavBar / WalkPeriodSwitch / WalkPeriodPicker
├── replay/                        地图与曲线联动（见下）
└── showcase/                      展示页：showcase_main.dart（组件）、replay_showcase.dart（回放联动）
```

## 与数据模型的对应

| 组件 / 枚举 | 数据模型 |
| --- | --- |
| `WalkGait`（walk / run / idle） | `SensorSample.gait`、`GaitSegment.gait` |
| `WalkGaitSegment.manual` | `gait_source = manual` |
| `WalkActivityType` | `Session.activity_type` |
| `WalkHistoryCard.recovered` | `Session.status = recovered` |

## 约定

- 数字一律等宽数字（`FontFeature.tabularFigures()`）。
- 估算类数值必须带口径说明：`WalkMetricTile.note` 是必填项。
- 图表每张只强调一个值，其余用浅色；未结束的周期用 `inProgress`。
- 系统开启「减少动态效果」时，记录中圆点不再闪烁。

## 地图与曲线联动（lib/ui/replay/）

与地图库无关。状态只放在一个 `WalkReplayController` 里，曲线、地图、回放条都只读写它。

```
曲线拖动 ─▶ WalkReplayController ─▶ 地图高亮点 / 回放条读数 / 步态分段高亮
回放播放 ─▶ WalkReplayController ─▶ 曲线竖线 / 地图高亮点
```

| 文件 | 作用 |
| --- | --- |
| `track_data.dart` | `WalkTrack` / `WalkTrackPoint`、二分查找、范围、抽稀（`downsample`，保留暂停断点） |
| `replay_controller.dart` | 当前位置、播放（Ticker 驱动，默认 30 倍速）、拖动时暂停、松手恢复 |
| `map_adapter.dart` | 地图抽象接口 `WalkMapAdapter`（5 个方法）+ 着色比例与取色工具 |
| `canvas_map_adapter.dart` | 不依赖任何地图库的简易地图，联动先跑起来，也可当参考实现和测试替身 |
| `metric_curve.dart` | 速度 / 海拔 / 噪音 / 步频曲线，自绘，可拖动，数据缺失时显示空状态 |
| `replay_bar.dart` | 播放 / 暂停 + 进度条 + 当前读数 + 倍速 |
| `replay_view.dart` | 把以上拼成「地图 + 回放条 + 指标切换 + 曲线」，并提供与步态分段条的联动扩展 |
| `demo_track.dart` | 482 个点的演示轨迹（4.82 km，含一段跑步和一次暂停） |

运行演示：`flutter run -t lib/ui/showcase/replay_showcase.dart`

### 接入真地图

实现 `WalkMapAdapter` 的 5 个方法，把 `CanvasMapAdapter` 换掉即可，其余代码不用改：

| 方法 | 要做的事 |
| --- | --- |
| `buildMap` | 返回地图 Widget |
| `setTrack` | 画轨迹；按暂停点切成多段；`coloring` 不为 none 时用 `walkColorFractions` + `walkSampleRamp` 逐段取色 |
| `setCursor` | 移动当前位置点（回放时每帧调用，要轻量） |
| `fitTrack` | 镜头适配整条轨迹，`padding` 给浮层让位 |
| `followCursor` | 回放时镜头是否跟随 |

### 已知限制

- 曲线横轴是距离，纵轴是单一指标；不支持双轴叠加。
- 超长记录（超过约 3600 点）请先 `track.downsample(1200)` 再交给曲线；地图仍用原始点。
- `CanvasMapAdapter` 没有底图瓦片，缩放和平移也没做，仅用于演示。
- 播放使用 `Ticker`，要求控制器的 `vsync` 来自 `SingleTickerProviderStateMixin`；在页面销毁时务必调用 `dispose()`。

## 没做的部分

- 地图和缩略轨迹：`WalkHistoryCard.thumbnail` 由调用方传入。
- 真实地图适配器（MapLibre / Google Maps / Apple Maps）：地图库待定，接口已留好。
- 引导页、隐私区域管理页：属于页面，不是可复用组件。
- 深色模式。
