<p align="center">
  <img src="docs/images/banner.png" alt="步行记录 Walk Log：开源的 Flutter 散步记录 App" width="100%">
</p>

<h1 align="center">步行记录 · Walk Log</h1>

<p align="center">
  记录每一次散步：GPS 轨迹、距离、速度与海拔，回放路线，看见坚持。<br>
  一个用 Flutter 写的开源散步记录 App，支持 Android 和 iOS，数据只保存在你的手机上。
</p>

<p align="center">
  <a href="#功能">功能</a> ·
  <a href="#界面预览">界面预览</a> ·
  <a href="#快速开始">快速开始</a> ·
  <a href="#项目结构">项目结构</a> ·
  <a href="#路线图">路线图</a> ·
  <a href="#参与贡献">参与贡献</a> ·
  <a href="#许可证">许可证</a>
</p>

---

## 为什么做这个 App

市面上的运动 App 大多围绕跑步和训练，需要注册账号，数据存在云端。**步行记录**只想把一件小事做好：出门散步时点一下「开始」，回来后能看到走了哪条路、走了多远、什么时候走得快。

- **专注散步**：界面和统计都按日常步行设计，不是训练工具。
- **不需要账号**：没有服务器，所有记录用 SQLite 保存在本机。
- **不怕被系统杀掉**：轨迹每 5 秒落盘一次，App 意外退出后还能接着记。

## 功能

### 实时记录
- 开始 / 暂停 / 继续 / 结束，结束前有摘要确认；太短的记录（不到 50 米或 1 分钟）会询问是否保存。
- 三档采集精度：**省电**（5 秒一次）、**标准**（每秒一次）、**高精度**（最高精度，不做距离过滤）。
- 定位点过滤：精度差于 30 米的点、速度超过 25 km/h 的漂移点、原地抖动都不计入距离，但原始点仍然保存，方便以后重新分析。
- 实时显示距离、时长、当前速度和配速。

### 地图与朝向
- 基于 [MapLibre](https://maplibre.org/) 和 [OpenFreeMap](https://openfreemap.org/) 矢量地图，免费、无需 API Key。
- 显示当前位置和手机朝向（指南针），定位按钮的交互仿照谷歌地图：**自由 → 跟随 → 按朝向旋转**，拖动地图自动退出跟随。

### 后台记录
- **Android**：前台服务 + 常驻通知，锁屏、切到其他 App 都会继续记录；Android 13+ 会申请通知权限。
- **iOS**：后台定位模式，状态栏显示蓝色定位指示；开始前会检查「精确位置」是否打开。

### 异常恢复
- App 被系统杀掉后，下次打开会提示上次没有正常结束的记录，可以**继续记录**（3 小时内）、**保存**或**丢弃**。
- 距离、时长和轨迹全部从已保存的轨迹点重新计算，切到后台时会立即落盘缓冲中的点。

### 历史、详情与回放
- 历史列表按时间倒序，点进去看单次记录详情。
- **轨迹回放**：按速度或海拔给轨迹着色，地图和速度 / 海拔曲线联动，可拖动进度条和调整倍速。
- 汇总距离、时长、移动时长、最高速度、累计爬升和卡路里（按 MET 和体重估算）。

### 统计
- 按**日 / 月 / 年**查看总距离、总时长、卡路里、平均速度、最长一次和累计爬升，柱状图加每日热力日历。
- 统计按记录开始时所在时区的本地日期归属，出国旅行时日期不会错乱。

### Android 桌面小组件
- **宽版 4×2**：今日距离、次数、累计时长、最近一次，一键开始。
- **紧凑版 2×2**：今日距离和开始按钮。
- 记录中会切换成本次距离、实时计时、当前速度，并提供暂停 / 继续 / 结束按钮；跟随系统深浅色。

### 设置
- 个人资料（体重用于估算卡路里）、定位和通知权限状态、采集精度、清除全部数据。

## 界面预览

<p align="center">
  <img src="docs/images/screens.png" alt="实时记录、轨迹回放、历史与统计、桌面小组件四个界面" width="100%">
</p>

> 上图为按 App 设计规范绘制的界面示意图，实际界面以运行效果为准。

## 技术栈

| 方面 | 选型 |
|---|---|
| 框架 | Flutter（Material 3，`material_ui` 包）、Dart 3 |
| 定位 | [`geolocator`](https://pub.dev/packages/geolocator)：Android 前台服务，iOS 后台定位 |
| 地图 | [`maplibre_gl`](https://pub.dev/packages/maplibre_gl) + OpenFreeMap Liberty 样式 |
| 本地数据库 | [`drift`](https://pub.dev/packages/drift)（SQLite），Repository 接口隔离存储实现 |
| 时区 | [`timezone`](https://pub.dev/packages/timezone)：按 IANA 时区计算本地日期 |
| 权限与设置 | [`permission_handler`](https://pub.dev/packages/permission_handler)、[`shared_preferences`](https://pub.dev/packages/shared_preferences) |
| 桌面小组件 | Android 原生 `AppWidgetProvider`（Kotlin + RemoteViews），通过 MethodChannel 与 Dart 通信 |

## 快速开始

### 环境要求

- Flutter 3.47 或更高（Dart 3.14）
- Android：Android Studio，`compileSdk 37`，JDK 17
- iOS：Xcode，最低支持 **iOS 15.5**（MapLibre 的要求）

### 运行

```bash
git clone https://github.com/<你的用户名>/flutter_walk_app.git
cd flutter_walk_app
flutter pub get

# 修改了 lib/data/db/tables.dart 时需要重新生成数据库代码
dart run build_runner build --delete-conflicting-outputs

flutter run
```

### Android

- 包名：`org.eu.lyaotian.flutter_walk_app`。Fork 后如果要发布自己的版本，请在 `android/app/build.gradle.kts` 改成你自己的 `applicationId`。
- Release 构建目前使用 debug 签名，正式发布前需要在 `build.gradle.kts` 里配置你自己的签名。
- 后台记录依赖前台服务；部分厂商的省电策略仍可能停止后台定位，建议在系统设置里把本 App 设为「不限制电池使用」。

### iOS

- Bundle ID：`org.eu.lyaotian.flutterWalkApp`（Bundle ID 不能包含下划线）。
- 用 Xcode 打开 `ios/Runner.xcworkspace`，在 **Signing & Capabilities** 里把 Team 换成你自己的开发者账号。
- 免费的 Personal Team 可以装到自己的 iPhone 上调试，但不能打包上架用的 IPA；`flutter build ipa` 需要加入 Apple Developer Program。

## 权限说明

| 权限 | 平台 | 用途 |
|---|---|---|
| 精确位置（使用期间） | Android / iOS | 记录轨迹、显示当前位置 |
| 后台定位 | iOS（`UIBackgroundModes: location`） | 锁屏或切到其他 App 后继续记录 |
| 前台服务（位置类型） | Android | 后台继续定位 |
| 通知 | Android 13+ | 在通知栏显示「正在记录」 |
| 网络 | Android / iOS | 只用于加载地图瓦片 |

App 不上传任何位置数据，也没有统计、广告或崩溃上报 SDK。

## 项目结构

```
lib/
├── main.dart                 App 入口、记录页、页面导航
├── data/                     数据层
│   ├── models.dart           数据模型（记录、轨迹点、步态分段、日统计…）
│   ├── db/                   drift 表定义与数据库连接
│   ├── repo/                 Repository 接口与 drift 实现
│   └── walk_data.dart        打开数据库、组装各 Repository
├── domain/                   纯 Dart 的业务逻辑（可直接单元测试）
│   ├── recording_session.dart  定位点缓冲、5 秒批量写库、暂停/结束
│   ├── recovery.dart           异常退出后的恢复与「继续记录」
│   ├── track_math.dart         距离、爬升、按轨迹点重算汇总
│   ├── calories.dart           MET 卡路里估算
│   ├── stats_view.dart         日 / 月 / 年统计视图
│   └── …                       格式化、时区、回放数据
├── location/                 定位、权限、采集精度
├── pages/                    历史、统计、设置、记录详情
├── ui/
│   ├── theme/                Material 3 主题与设计 token
│   ├── components/           通用组件（读数、按钮、图表、热力日历…）
│   └── replay/               实时地图、回放地图、曲线与回放控制器
└── widget/                   桌面小组件的数据同步与推送节流

android/app/src/main/kotlin/…  MainActivity 与桌面小组件（Kotlin）
docs/                           设计文档、高保真 UI、小组件方案、设计 token
test/                          单元测试与界面测试
```

### 记录的数据流

```
geolocator 定位流
   └─► WalkGpsTracker      过滤精度差 / 漂移 / 抖动的点，累计距离与速度
         └─► RecordingSession   缓冲轨迹点，每 5 秒批量写入 SQLite
               └─► SessionRepository (drift)
                     └─► 结束时写入汇总并重算当天的 DailyStat
```

界面只读取 Repository 和 domain 层的结果；地图通过与地图库无关的 `WalkMapAdapter` 接口接入，测试时可以换成纯 Canvas 实现。

## 测试

项目采用测试先行的方式开发，包含 400 多个单元测试和界面测试，覆盖数据库、恢复、统计、定位过滤、回放和桌面小组件同步等。

```bash
flutter analyze
flutter test
```

界面测试使用内存数据库和假的权限 / 小组件实现，不依赖真机和原生插件。

## 路线图

- [ ] 步行 / 跑步自动识别与分段（结合加速度计和步频）
- [ ] 数据导出 GPX / CSV
- [ ] 历史卡片轨迹缩略图
- [ ] 首次引导：体重设置、Android 电池优化白名单
- [ ] 低电量时自动切换省电模式
- [ ] 深色模式
- [ ] 日语 / 英语本地化
- [ ] iOS 桌面小组件
- [ ] 噪音、气温等环境数据

欢迎在 Issues 里提出想法。

## 参与贡献

欢迎提交 Issue 和 Pull Request：

1. Fork 本仓库并新建分支。
2. 修改代码时请补充或更新测试，提交前确认 `flutter analyze` 没有问题、`flutter test` 全部通过。
3. 提交前运行 `dart format lib test`。
4. 在 PR 里说明改动内容和验证方式；涉及定位或后台记录的改动，请写明在哪些真机上测试过。

## 致谢与数据来源

- 地图数据 © [OpenStreetMap](https://www.openstreetmap.org/copyright) 贡献者，以 ODbL 协议提供。
- 地图瓦片与样式由 [OpenFreeMap](https://openfreemap.org/) 提供，基于 [OpenMapTiles](https://openmaptiles.org/)。
- 地图渲染：[MapLibre Native](https://maplibre.org/)。
- 以及所有依赖的 Flutter / Dart 开源库的作者。

使用或分发本 App 时，请保留地图上的版权署名。

## 许可证

本项目以 [MIT License](LICENSE) 开源。你可以自由使用、修改和分发代码，包括用于商业用途，只需保留版权和许可声明。

App 图标和 `docs/images/` 下的宣传图同样以 MIT 许可提供。
