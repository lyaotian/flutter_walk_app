import 'package:material_ui/material_ui.dart';

/// 底部三栏导航：记录 / 历史 / 统计。
/// 直接使用 M3 NavigationBar，样式来自 buildWalkTheme()。
enum WalkTab { record, history, stats }

class WalkNavBar extends StatelessWidget {
  const WalkNavBar({super.key, required this.current, required this.onChanged});

  final WalkTab current;
  final ValueChanged<WalkTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: current.index,
      onDestinationSelected: (i) => onChanged(WalkTab.values[i]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.directions_walk_outlined),
          selectedIcon: Icon(Icons.directions_walk),
          label: '记录',
        ),
        NavigationDestination(
          icon: Icon(Icons.history),
          selectedIcon: Icon(Icons.history),
          label: '历史',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart),
          label: '统计',
        ),
      ],
    );
  }
}

/// 统计页的 日 / 月 / 年 切换。
enum WalkPeriod { day, month, year }

class WalkPeriodSwitch extends StatelessWidget {
  const WalkPeriodSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final WalkPeriod value;
  final ValueChanged<WalkPeriod> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: SegmentedButton<WalkPeriod>(
      segments: const [
        ButtonSegment(value: WalkPeriod.day, label: Text('日')),
        ButtonSegment(value: WalkPeriod.month, label: Text('月')),
        ButtonSegment(value: WalkPeriod.year, label: Text('年')),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
    ),
  );
}

/// 周期切换器：‹ 12月15日 周二 · 今天 ›
class WalkPeriodPicker extends StatelessWidget {
  const WalkPeriodPicker({
    super.key,
    required this.label,
    this.onPrev,
    this.onNext,
  });

  final String label;
  final VoidCallback? onPrev;

  /// 为 null 时右箭头置灰（已是最新周期）
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton(
        onPressed: onPrev,
        icon: const Icon(Icons.chevron_left),
        tooltip: '上一个',
      ),
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      IconButton(
        onPressed: onNext,
        icon: const Icon(Icons.chevron_right),
        tooltip: '下一个',
      ),
    ],
  );
}
