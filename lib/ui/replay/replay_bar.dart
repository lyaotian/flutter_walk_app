import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'replay_controller.dart';

/// 回放条：播放 / 暂停按钮 + 进度滑块 + 当前读数 + 倍速。
class WalkReplayBar extends StatelessWidget {
  const WalkReplayBar({
    super.key,
    required this.controller,
    this.startClock,
    this.speedOptions = const [10, 30, 60],
  });

  final WalkReplayController controller;

  /// 记录开始的墙上时间，用于把进度显示成「18:41」；缺省则显示已用时长
  final DateTime? startClock;
  final List<double> speedOptions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final cur = controller.current;
        final km = cur?.distanceKm ?? 0;
        final el = cur?.elapsed ?? Duration.zero;
        final clock = startClock == null
            ? _mmss(el)
            : _hhmm(startClock!.add(el));
        return Container(
          color: cs.surfaceContainerLow,
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: controller.playing ? '暂停回放' : '播放回放',
                child: Material(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(WalkRadius.md),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(WalkRadius.md),
                    onTap: controller.toggle,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        controller.playing
                            ? Icons.pause
                            : (controller.atEnd
                                  ? Icons.replay
                                  : Icons.play_arrow),
                        color: cs.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Slider(
                  value: controller.fraction,
                  onChangeStart: (_) => controller.beginScrub(),
                  onChanged: controller.seekToFraction,
                  onChangeEnd: (_) => controller.endScrub(),
                ),
              ),
              SizedBox(
                width: 92,
                child: Text(
                  '${km.toStringAsFixed(2)} km · $clock',
                  textAlign: TextAlign.right,
                  style: text.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              PopupMenuButton<double>(
                tooltip: '回放倍速',
                initialValue: controller.speedMultiplier,
                onSelected: (v) => controller.speedMultiplier = v,
                icon: Icon(Icons.speed, size: 20, color: cs.onSurfaceVariant),
                itemBuilder: (_) => [
                  for (final s in speedOptions)
                    PopupMenuItem(
                      value: s,
                      child: Text('${s.toStringAsFixed(0)}×'),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static String _mmss(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  static String _hhmm(DateTime t) =>
      '${t.hour}:${t.minute.toString().padLeft(2, '0')}';
}
