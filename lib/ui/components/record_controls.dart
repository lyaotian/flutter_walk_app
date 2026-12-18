import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'chips.dart';
import 'metric.dart';

/// 开始 / 暂停 / 继续 大按钮（96 dp）。
/// 状态变化时方↔圆变形（250 ms）。
enum WalkFabKind { start, pause, resume }

class WalkRecordFab extends StatelessWidget {
  const WalkRecordFab({super.key, required this.kind, required this.onPressed});

  final WalkFabKind kind;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (icon, bg, fg, radius, label) = switch (kind) {
      WalkFabKind.start => (
        Icons.play_arrow,
        cs.primary,
        cs.onPrimary,
        WalkRadius.xxl,
        '开始步行',
      ),
      WalkFabKind.pause => (
        Icons.pause,
        cs.primaryContainer,
        cs.onPrimaryContainer,
        WalkRadius.xxl,
        '暂停',
      ),
      WalkFabKind.resume => (
        Icons.play_arrow,
        cs.primary,
        cs.onPrimary,
        WalkSize.fabLarge / 2,
        '继续',
      ),
    };
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: AnimatedContainer(
          duration: WalkMotion.medium,
          curve: WalkMotion.standard,
          width: WalkSize.fabLarge,
          height: WalkSize.fabLarge,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: const [
              BoxShadow(
                color: Color(0x21000000),
                blurRadius: 8,
                spreadRadius: 3,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onPressed,
            child: Center(child: Icon(icon, size: 40, color: fg)),
          ),
        ),
      ),
    );
  }
}

/// 侧按钮（56×56）+ 下方文字：结束、锁定、模式等。
class WalkSideButton extends StatelessWidget {
  const WalkSideButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// true 时用错误色容器（结束按钮）
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = destructive ? cs.errorContainer : cs.surfaceContainerHighest;
    final fg = destructive ? cs.onErrorContainer : cs.onSurfaceVariant;
    return SizedBox(
      width: 64,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: label,
            child: Material(
              color: bg,
              borderRadius: BorderRadius.circular(WalkRadius.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(WalkRadius.lg),
                onTap: onPressed,
                child: SizedBox(
                  width: WalkSize.fabStandard,
                  height: WalkSize.fabStandard,
                  child: Icon(icon, color: fg),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// 记录页顶部浮层：状态 + 步态 + 距离 + 三项读数。
class WalkRecordOverlay extends StatelessWidget {
  const WalkRecordOverlay({
    super.key,
    required this.recording,
    required this.gait,
    required this.distance,
    required this.duration,
    required this.speed,
    required this.pace,
    this.micActive = false,
    this.gpsAccuracy,
    this.compact = false,
  });

  final bool recording;
  final WalkGait gait;

  /// 已格式化，例如 "2.36"
  final String distance;
  final String duration;

  /// 暂停时传 null，显示「—」
  final String? speed;
  final String? pace;
  final bool micActive;

  /// 例如 "±5 m"
  final String? gpsAccuracy;

  /// 上拉面板展开时收成一行
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: cs.surfaceContainerLowest,
      elevation: WalkElevation.level2,
      borderRadius: BorderRadius.circular(compact ? 24 : WalkRadius.xxl),
      child: AnimatedSize(
        duration: WalkMotion.medium,
        curve: WalkMotion.standard,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(12, 10, 18, 10)
              : const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: compact ? _compact(cs, text) : _full(cs, text),
        ),
      ),
    );
  }

  Widget _compact(ColorScheme cs, TextTheme text) => Row(
    children: [
      WalkRecordStatusChip(recording: recording),
      const SizedBox(width: 6),
      WalkGaitChip(gait: gait, compact: true),
      const Spacer(),
      Text(distance, style: WalkType.metricXS.copyWith(color: cs.onSurface)),
      const SizedBox(width: 2),
      Text('km', style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
      const SizedBox(width: 14),
      Text(duration, style: WalkType.metricXS.copyWith(color: cs.onSurface)),
    ],
  );

  Widget _full(ColorScheme cs, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          WalkRecordStatusChip(recording: recording),
          const SizedBox(width: 8),
          WalkGaitChip(gait: gait),
          const Spacer(),
          if (micActive) ...[
            Icon(Icons.mic, size: 16, color: cs.tertiary),
            const SizedBox(width: 2),
            Text('噪音', style: text.labelMedium?.copyWith(color: cs.tertiary)),
            const SizedBox(width: 10),
          ],
          if (gpsAccuracy != null) ...[
            Icon(Icons.gps_fixed, size: 16, color: cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              gpsAccuracy!,
              style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
      const SizedBox(height: 6),
      WalkMetric(value: distance, unit: 'km'),
      const SizedBox(height: 12),
      Divider(height: 1, color: cs.outlineVariant),
      const SizedBox(height: 12),
      WalkMetricRow(
        items: [
          WalkMetricItem('时长', duration),
          WalkMetricItem(
            '当前速度',
            speed ?? '—',
            unit: speed == null ? null : 'km/h',
          ),
          WalkMetricItem('配速', pace ?? '—', unit: pace == null ? null : '/km'),
        ],
      ),
    ],
  );
}

/// 底部控制面板：结束 / 主按钮 / 锁定。
/// 用法：放在 Stack 底部，或作为 persistent bottom sheet 的内容。
class WalkControlPanel extends StatelessWidget {
  const WalkControlPanel({
    super.key,
    required this.fabKind,
    required this.onFab,
    this.onStop,
    this.onLock,
    this.onMode,
    this.onNoise,
    this.modeLabel = '标准模式',
    this.modeIcon = Icons.tune,
    this.footer,
    this.expandedChild,
  });

  final WalkFabKind fabKind;
  final VoidCallback onFab;

  /// 为 null 时（待开始状态）左侧显示「模式」按钮
  final VoidCallback? onStop;
  final VoidCallback? onLock;
  final VoidCallback? onMode;

  /// 待开始状态下右侧「噪音」按钮的回调
  final VoidCallback? onNoise;
  final String modeLabel;

  /// 待开始状态下左侧按钮的图标，一般跟着当前模式变
  final IconData modeIcon;

  /// 按钮下方的一行提示
  final Widget? footer;

  /// 上拉后显示的更多指标
  final Widget? expandedChild;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final idle = fabKind == WalkFabKind.start;
    final fabLabel = switch (fabKind) {
      WalkFabKind.start => '开始步行',
      WalkFabKind.pause => '暂停',
      WalkFabKind.resume => '继续',
    };
    return Material(
      color: cs.surfaceContainerLow,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WalkRadius.xxl),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  idle
                      ? WalkSideButton(
                          icon: modeIcon,
                          label: modeLabel,
                          onPressed: onMode,
                        )
                      : WalkSideButton(
                          icon: Icons.stop,
                          label: '结束',
                          onPressed: onStop,
                          destructive: true,
                        ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      WalkRecordFab(kind: fabKind, onPressed: onFab),
                      const SizedBox(height: 6),
                      Text(
                        fabLabel,
                        style: text.labelLarge?.copyWith(color: cs.onSurface),
                      ),
                    ],
                  ),
                  WalkSideButton(
                    icon: idle ? Icons.mic_off : Icons.lock_outline,
                    label: idle ? '噪音 关' : '锁定按钮',
                    onPressed: idle ? onNoise : onLock,
                  ),
                ],
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: DefaultTextStyle(
                  style: text.bodySmall!.copyWith(color: cs.onSurfaceVariant),
                  child: footer!,
                ),
              ),
            if (expandedChild != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: expandedChild,
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
