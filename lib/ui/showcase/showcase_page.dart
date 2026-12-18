import 'package:material_ui/material_ui.dart';

import '../components/components.dart';

/// 组件展示页。运行：
///   flutter run -t lib/ui/showcase/showcase_main.dart
class WalkShowcasePage extends StatefulWidget {
  const WalkShowcasePage({super.key});

  @override
  State<WalkShowcasePage> createState() => _WalkShowcasePageState();
}

class _WalkShowcasePageState extends State<WalkShowcasePage> {
  bool _recording = true;
  WalkGait _gait = WalkGait.walk;
  WalkTab _tab = WalkTab.record;
  WalkPeriod _period = WalkPeriod.month;
  int _sel = 3;
  bool _auto = true;
  late List<WalkGaitSegment> _segs = const [
    WalkGaitSegment(
      gait: WalkGait.walk,
      duration: Duration(minutes: 14, seconds: 30),
      distanceKm: 1.30,
    ),
    WalkGaitSegment(
      gait: WalkGait.idle,
      duration: Duration(minutes: 1, seconds: 36),
    ),
    WalkGaitSegment(
      gait: WalkGait.walk,
      duration: Duration(minutes: 16),
      distanceKm: 1.62,
    ),
    WalkGaitSegment(
      gait: WalkGait.run,
      duration: Duration(minutes: 3, seconds: 48),
      distanceKm: 0.41,
    ),
    WalkGaitSegment(
      gait: WalkGait.walk,
      duration: Duration(minutes: 11, seconds: 18),
      distanceKm: 1.10,
    ),
    WalkGaitSegment(
      gait: WalkGait.idle,
      duration: Duration(minutes: 1, seconds: 36),
    ),
    WalkGaitSegment(
      gait: WalkGait.walk,
      duration: Duration(minutes: 9, seconds: 36),
      distanceKm: 0.39,
    ),
  ];

  static const _dec = {
    1: 3.2,
    2: 5.6,
    4: 4.1,
    5: 2.8,
    6: 8.4,
    7: 6.2,
    8: 3.9,
    10: 4.6,
    11: 5.1,
    12: 7.3,
    13: 9.6,
    14: 3.4,
    15: 6.02,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget h(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
      child: Text(t, style: text.titleMedium?.copyWith(color: cs.primary)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('组件展示')),
      bottomNavigationBar: WalkNavBar(
        current: _tab,
        onChanged: (t) => setState(() => _tab = t),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          h('读数'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 32,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: const [
                WalkMetric(value: '2.36', unit: 'km'),
                WalkMetric.large(value: '6.02', unit: 'km'),
                WalkMetric.small(value: '116', unit: 'kcal'),
              ],
            ),
          ),

          h('状态'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                WalkRecordStatusChip(recording: _recording),
                WalkGaitChip(gait: _gait),
                const WalkGaitChip(gait: WalkGait.run, compact: true),
                const WalkTypeTag(type: WalkActivityType.walking),
                const WalkTypeTag(type: WalkActivityType.running),
                const WalkTypeTag(type: WalkActivityType.mixed),
                const WalkBadge('已恢复'),
                const WalkMapChip(
                  icon: Icons.wb_cloudy_outlined,
                  label: '9°C 渋谷区',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: Text(_recording ? '切换为暂停' : '切换为记录中'),
                  onSelected: (_) => setState(() {
                    _recording = !_recording;
                    _gait = _recording ? WalkGait.walk : WalkGait.idle;
                  }),
                  selected: false,
                ),
                for (final g in WalkGait.values)
                  ChoiceChip(
                    label: Text(g.label),
                    selected: _gait == g,
                    onSelected: (_) => setState(() => _gait = g),
                  ),
              ],
            ),
          ),

          h('记录页浮层'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: WalkRecordOverlay(
              recording: _recording,
              gait: _gait,
              distance: '2.36',
              duration: '27:48',
              speed: _recording ? '5.4' : null,
              pace: _recording ? "11'07\"" : null,
              micActive: true,
              gpsAccuracy: '±5 m',
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: WalkRecordOverlay(
              recording: true,
              gait: WalkGait.walk,
              distance: '2.36',
              duration: '27:48',
              speed: '5.4',
              pace: "11'07\"",
              compact: true,
            ),
          ),

          h('指标卡'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.45,
              children: const [
                WalkMetricTile(
                  icon: Icons.landscape_outlined,
                  label: '海拔',
                  value: '38',
                  unit: 'm',
                  note: '累计爬升 24 m · 气压计',
                ),
                WalkMetricTile(
                  icon: Icons.local_fire_department_outlined,
                  label: '卡路里',
                  value: '116',
                  unit: 'kcal',
                  note: '估算值 · 按移动时间计',
                ),
                WalkMetricTile(
                  icon: Icons.device_thermostat,
                  label: '气温',
                  value: '9',
                  unit: '°C',
                  note: '区域天气数据，非现场实测',
                ),
                WalkMetricTile(
                  icon: Icons.graphic_eq,
                  label: '噪音',
                  value: '62',
                  unit: 'dB',
                  note: '仅供参考 · 不录音',
                  trailing: WalkMiniBars(
                    values: [
                      .4,
                      .55,
                      .48,
                      .7,
                      .62,
                      .8,
                      .66,
                      .58,
                      .74,
                      .9,
                      .72,
                      .6,
                    ],
                  ),
                ),
              ],
            ),
          ),

          h('底部控制面板'),
          WalkControlPanel(
            fabKind: _recording ? WalkFabKind.pause : WalkFabKind.resume,
            onFab: () => setState(() {
              _recording = !_recording;
              _gait = _recording ? WalkGait.walk : WalkGait.idle;
            }),
            onStop: () async {
              final ok = await showEndRecordingDialog(
                context,
                distance: '2.36',
                duration: '27:48',
                kcal: '116',
              );
              if (ok == true && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showWalkSnack('已保存', icon: Icons.check);
              }
            },
            onLock: () {},
            footer: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('海拔 38 m'),
                SizedBox(width: 14),
                Text('116 kcal 估算'),
              ],
            ),
          ),

          h('步态分段条（点一段，再用分段按钮改标）'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WalkGaitBar(
                  segments: _segs,
                  selected: _sel,
                  onSelected: (i) => setState(() => _sel = i),
                ),
                const SizedBox(height: 8),
                WalkGaitLegend(segments: _segs),
                const SizedBox(height: 12),
                WalkSegmentEditor(
                  index: _sel,
                  segment: _segs[_sel],
                  timeRange: '19:10–19:14',
                  cadenceSpm: _segs[_sel].gait == WalkGait.run ? 156 : 119,
                  onRelabel: (g) => setState(() {
                    _segs = [
                      for (var i = 0; i < _segs.length; i++)
                        i == _sel
                            ? _segs[i].copyWith(gait: g, manual: true)
                            : _segs[i],
                    ];
                  }),
                ),
              ],
            ),
          ),

          h('历史卡片（左滑删除）'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                const WalkGroupHeader(
                  title: '2026年12月',
                  trailing: '70.2 km · 17 次',
                ),
                WalkHistoryCard(
                  dateLabel: '12月15日 周二 · 18:12',
                  title: '傍晚步行',
                  type: WalkActivityType.mixed,
                  distanceKm: 4.82,
                  duration: const Duration(minutes: 58, seconds: 24),
                  kcal: 264,
                  thumbnail: ColoredBox(
                    color: cs.surfaceContainerHighest,
                    child: Icon(Icons.route, color: cs.primary),
                  ),
                  onTap: () {},
                  onMore: () {},
                  onDelete: () async => true,
                ),
                const SizedBox(height: 8),
                WalkHistoryCard(
                  dateLabel: '12月11日 周五 · 19:02',
                  title: '夜间步行',
                  type: WalkActivityType.walking,
                  recovered: true,
                  distanceKm: 5.10,
                  duration: const Duration(minutes: 58, seconds: 50),
                  kcal: 250,
                  thumbnail: ColoredBox(
                    color: cs.surfaceContainerHighest,
                    child: Icon(Icons.route, color: cs.primary),
                  ),
                  onMore: () {},
                ),
              ],
            ),
          ),

          h('统计'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WalkPeriodSwitch(
              value: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
          ),
          WalkPeriodPicker(label: '2026年12月', onPrev: () {}),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: WalkMetric.large(value: '70.2', unit: 'km'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WalkHeatCalendar(
              year: 2026,
              month: 12,
              kmByDay: _dec,
              today: DateTime(2026, 12, 15),
              onDayTap: (_) {},
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('13 日走得最远，9.6 km', style: text.titleSmall),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: WalkBarChart(
              values: [
                for (var d = 1; d <= 31; d++) d <= 15 ? (_dec[d] ?? 0) : null,
              ],
              labels: [for (var d = 1; d <= 31; d++) '$d'],
              labelStep: 7,
              highlight: 14,
              annotate: const {12: '9.6'},
              average: 4.7,
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: WalkStatGrid(
              cells: [
                WalkStatCell(label: '总距离', value: '70.2', unit: 'km'),
                WalkStatCell(
                  label: '总卡路里',
                  value: '3,479',
                  unit: 'kcal',
                  note: '估算值',
                ),
                WalkStatCell(label: '总时长', value: '13 时 46 分'),
                WalkStatCell(label: '平均速度', value: '5.1', unit: 'km/h'),
              ],
            ),
          ),

          h('设置项'),
          const WalkSettingsSection('数据采集'),
          WalkSettingsTile.toggle(
            icon: Icons.auto_mode,
            title: '自动判断步行/跑步',
            subtitle: '关闭后可手动锁定运动类型',
            value: _auto,
            onChanged: (v) => setState(() => _auto = v),
          ),
          WalkSettingsTile.navigate(
            icon: Icons.battery_saver,
            title: '采集精度',
            subtitle: '标准 · 每 1~2 秒定位',
          ),
          const WalkSettingsSection('权限状态'),
          WalkSettingsTile.permission(
            icon: Icons.location_on_outlined,
            title: '位置',
            subtitle: '始终允许',
            granted: true,
          ),
          WalkSettingsTile.permission(
            icon: Icons.mic_none,
            title: '麦克风',
            subtitle: '未授权，噪音采集不可用',
            granted: false,
            onOpenSettings: () {},
          ),
          const WalkSettingsSection('数据'),
          const WalkSettingsTile(
            icon: Icons.delete_forever_outlined,
            title: '清除所有数据',
            subtitle: '无法恢复',
            danger: true,
          ),

          h('对话框与提示'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () => showTooShortDialog(
                    context,
                    meters: '32 m',
                    duration: '0:41',
                  ),
                  child: const Text('过短提示'),
                ),
                FilledButton.tonal(
                  onPressed: () => showRecoverDialog(
                    context,
                    startedAt: '12月11日 19:02',
                    distance: '3.1 km',
                  ),
                  child: const Text('异常恢复'),
                ),
                FilledButton.tonal(
                  onPressed: () => ScaffoldMessenger.of(context)
                      .showRideDetected(
                        detail: '速度持续 60 秒超过 12 km/h，步频仅 32 spm',
                        cutAt: '18:52',
                        onCut: () {},
                      ),
                  child: const Text('乘车提示'),
                ),
                FilledButton.tonal(
                  onPressed: () =>
                      ScaffoldMessenger.of(context)
                          .showRunDetected(onRevert: () {}),
                  child: const Text('识别为跑步'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
