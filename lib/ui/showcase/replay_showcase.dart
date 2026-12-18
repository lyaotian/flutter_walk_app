import 'package:material_ui/material_ui.dart';

import '../components/components.dart';
import '../replay/canvas_map_adapter.dart';
import '../replay/demo_track.dart';
import '../replay/map_adapter.dart';
import '../replay/replay_controller.dart';
import '../replay/replay_view.dart';
import '../replay/track_data.dart';

/// 记录详情：地图 + 回放 + 曲线 + 步态分段联动演示。
///   flutter run -t lib/ui/showcase/replay_showcase.dart
void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildWalkTheme(),
    home: const ReplayShowcasePage(),
  ),
);

class ReplayShowcasePage extends StatefulWidget {
  const ReplayShowcasePage({super.key});

  @override
  State<ReplayShowcasePage> createState() => _ReplayShowcasePageState();
}

class _ReplayShowcasePageState extends State<ReplayShowcasePage>
    with SingleTickerProviderStateMixin {
  late final WalkReplayController _c = WalkReplayController(
    track: buildDemoTrack(),
    vsync: this,
  );
  WalkMapAdapter? _adapter;

  final _segs = const [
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 换成真地图时，只替换这一行
    _adapter ??= CanvasMapAdapter(palette: context.walk);
  }

  @override
  void dispose() {
    _c.dispose();
    _adapter?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('傍晚步行'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.ios_share)),
        ],
      ),
      body: ListView(
        children: [
          WalkReplayView(
            controller: _c,
            adapter: _adapter!,
            startClock: DateTime(2026, 12, 15, 18, 12),
            curveTitles: const {
              WalkMetricKind.speed: '后半程更快，最高 6.2 km/h',
              WalkMetricKind.elevation: '公园里最高 52 m，回程一路下坡',
              WalkMetricKind.noise: '进入明治通り后噪音明显升高',
              WalkMetricKind.cadence: '步频稳定在 115~127 之间',
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('分段判断（点一段，回放跳到那里）', style: text.titleSmall),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WalkGaitBar(
                    segments: _segs,
                    selected: _c.segmentAtCursor(_segs),
                    onSelected: (i) => _c.seekToSegment(_segs, i),
                  ),
                  const SizedBox(height: 8),
                  WalkGaitLegend(segments: _segs),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
