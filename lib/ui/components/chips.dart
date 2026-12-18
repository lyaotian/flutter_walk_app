import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';

/// 步态。对应数据模型 SensorSample.gait / GaitSegment.gait。
enum WalkGait { walk, run, idle }

extension WalkGaitX on WalkGait {
  String get label => switch (this) {
    WalkGait.walk => '步行',
    WalkGait.run => '跑步',
    WalkGait.idle => '静止',
  };

  IconData get icon => switch (this) {
    WalkGait.walk => Icons.directions_walk,
    WalkGait.run => Icons.directions_run,
    WalkGait.idle => Icons.pause_circle_outline,
  };

  Color color(WalkPalette p) => switch (this) {
    WalkGait.walk => p.gaitWalk,
    WalkGait.run => p.gaitRun,
    WalkGait.idle => p.gaitIdle,
  };
  Color container(WalkPalette p) => switch (this) {
    WalkGait.walk => p.gaitWalkContainer,
    WalkGait.run => p.gaitRunContainer,
    WalkGait.idle => p.gaitIdleContainer,
  };
  Color onContainer(WalkPalette p) => switch (this) {
    WalkGait.walk => p.onGaitWalkContainer,
    WalkGait.run => p.onGaitRunContainer,
    WalkGait.idle => p.onGaitIdleContainer,
  };
}

/// 记录页浮层上的当前判断状态：步行 / 跑步 / 静止。
class WalkGaitChip extends StatelessWidget {
  const WalkGaitChip({super.key, required this.gait, this.compact = false});

  final WalkGait gait;

  /// 紧凑模式只显示图标
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final fg = gait.onContainer(p);
    return Semantics(
      label: '当前判断：${gait.label}',
      child: AnimatedContainer(
        duration: WalkMotion.short,
        curve: WalkMotion.standard,
        height: 28,
        padding: EdgeInsets.only(left: 8, right: compact ? 8 : 12),
        decoration: ShapeDecoration(
          color: gait.container(p),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(gait.icon, size: 18, color: fg),
            if (!compact) ...[
              const SizedBox(width: 5),
              Text(
                gait.label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: fg, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 记录状态：记录中（红点闪烁）/ 已暂停。
class WalkRecordStatusChip extends StatefulWidget {
  const WalkRecordStatusChip({super.key, required this.recording});

  final bool recording;

  @override
  State<WalkRecordStatusChip> createState() => _WalkRecordStatusChipState();
}

class _WalkRecordStatusChipState extends State<WalkRecordStatusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: WalkMotion.recBlink,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant WalkRecordStatusChip old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.recording && !reduce) {
      if (!_blink.isAnimating) _blink.repeat(reverse: true);
    } else {
      _blink.stop();
      _blink.value = 0;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final rec = widget.recording;
    final bg = rec ? p.recording : p.paused;
    final fg = rec ? p.onRecording : p.onPaused;
    final dot = rec ? p.recordingDot : p.pausedDot;
    return Semantics(
      label: rec ? '记录中' : '已暂停',
      child: Container(
        height: 28,
        padding: const EdgeInsets.only(left: 10, right: 12),
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0.25).animate(_blink),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dot,
                  shape: rec ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: rec ? null : BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              rec ? '记录中' : '已暂停',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: fg, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// 历史卡片上的运动类型小标签。
class WalkTypeTag extends StatelessWidget {
  const WalkTypeTag({super.key, required this.type});

  final WalkActivityType type;

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final cs = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (type) {
      WalkActivityType.walking => (
        p.gaitWalkContainer,
        p.onGaitWalkContainer,
        Icons.directions_walk,
      ),
      WalkActivityType.running => (
        p.gaitRunContainer,
        p.onGaitRunContainer,
        Icons.directions_run,
      ),
      WalkActivityType.mixed => (
        cs.secondaryContainer,
        cs.onSecondaryContainer,
        null,
      ),
    };
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            type.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// 对应 Session.activity_type；枚举保留扩展（后续加入骑行等）
enum WalkActivityType { walking, running, mixed }

extension WalkActivityTypeX on WalkActivityType {
  String get label => switch (this) {
    WalkActivityType.walking => '步行',
    WalkActivityType.running => '跑步',
    WalkActivityType.mixed => '混合',
  };
}

/// 小徽标：「已恢复」等，使用第三色容器。
class WalkBadge extends StatelessWidget {
  const WalkBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.tertiaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: cs.onTertiaryContainer),
      ),
    );
  }
}

/// 地图上的悬浮 Chip（气温、GPS 精度等）。
class WalkMapChip extends StatelessWidget {
  const WalkMapChip({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLowest,
      elevation: WalkElevation.level1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WalkRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
        child: SizedBox(
          height: 32,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: WalkSize.iconSmall,
                color: iconColor ?? cs.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: cs.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
