import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';

/// 通用确认对话框：图标 + 标题 + 正文 + 可选摘要行 + 两个按钮。
/// 返回 true = 确认，false = 取消，null = 点外部关闭。
Future<bool?> showWalkDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  Widget? content,
  String? message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructiveCancel = false,
  List<WalkSummaryItem>? summary,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final text = Theme.of(ctx).textTheme;
      return AlertDialog(
        icon: Icon(icon, color: cs.primary),
        title: Text(title, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message != null)
              Text(
                message,
                style: text.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ?content,
            if (summary != null) ...[
              const SizedBox(height: 14),
              WalkSummaryRow(items: summary),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: destructiveCancel
                ? TextButton.styleFrom(foregroundColor: cs.error)
                : null,
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
}

/// [showWalkChoiceDialog] 里的一个选项。
class WalkDialogChoice<T> {
  const WalkDialogChoice(
    this.value,
    this.label, {
    this.primary = false,
    this.destructive = false,
  });

  final T value;
  final String label;

  /// 主操作：实心按钮
  final bool primary;

  /// 危险操作：红色文字
  final bool destructive;
}

/// 三个或更多选项的对话框。按钮宽度放不下时由系统自动换成竖排。
/// 返回所选项的 value；点到对话框外返回 null。
Future<T?> showWalkChoiceDialog<T>(
  BuildContext context, {
  required IconData icon,
  required String title,
  String? message,
  List<WalkSummaryItem>? summary,
  required List<WalkDialogChoice<T>> choices,
}) {
  return showDialog<T>(
    context: context,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final text = Theme.of(ctx).textTheme;
      return AlertDialog(
        icon: Icon(icon, color: cs.primary),
        title: Text(title, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message != null)
              Text(
                message,
                style: text.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            if (summary != null) ...[
              const SizedBox(height: 14),
              WalkSummaryRow(items: summary),
            ],
          ],
        ),
        actions: [
          for (final c in choices)
            c.primary
                ? FilledButton(
                    onPressed: () => Navigator.pop(ctx, c.value),
                    child: Text(c.label),
                  )
                : TextButton(
                    onPressed: () => Navigator.pop(ctx, c.value),
                    style: c.destructive
                        ? TextButton.styleFrom(foregroundColor: cs.error)
                        : null,
                    child: Text(c.label),
                  ),
        ],
      );
    },
  );
}

class WalkSummaryItem {
  const WalkSummaryItem(this.label, this.value);
  final String label;
  final String value;
}

/// 对话框里的摘要：复述这次的距离 / 时长 / 卡路里，让用户确认没有误按。
class WalkSummaryRow extends StatelessWidget {
  const WalkSummaryRow({super.key, required this.items});

  final List<WalkSummaryItem> items;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(WalkRadius.md),
      ),
      // 窄屏（360 宽的手机上对话框只有 280 宽）三项放不下时，
      // 每项在自己那一份宽度里等比缩小，而不是溢出
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var n = 0; n < items.length; n++) ...[
            if (n > 0) const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items[n].label,
                      style: text.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[n].value,
                      style: text.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 结束记录二次确认。调用前应先暂停记录。
Future<bool?> showEndRecordingDialog(
  BuildContext context, {
  required String distance,
  required String duration,
  required String kcal,
}) => showWalkDialog(
  context,
  icon: Icons.flag_outlined,
  title: '结束这次步行？',
  message: '结束后保存到历史，可以在详情页回放轨迹和曲线。',
  summary: [
    WalkSummaryItem('距离', '$distance km'),
    WalkSummaryItem('时长', duration),
    WalkSummaryItem('卡路里（估算）', kcal),
  ],
  confirmLabel: '结束并保存',
  cancelLabel: '继续步行',
);

/// 过短提示：距离 < 50 m 或时长 < 1 分钟。true = 保存，false = 丢弃。
Future<bool?> showTooShortDialog(
  BuildContext context, {
  required String meters,
  required String duration,
}) => showWalkDialog(
  context,
  icon: Icons.timer_off_outlined,
  title: '这次记录很短',
  message: '只走了 $meters，用时 $duration，不足 50 米或 1 分钟。可能是误触开始，要保存吗？',
  confirmLabel: '保存',
  cancelLabel: '丢弃',
  destructiveCancel: true,
);

/// 异常退出恢复。true = 继续记录，false = 结束并保存。
Future<bool?> showRecoverDialog(
  BuildContext context, {
  required String startedAt,
  required String distance,
}) => showWalkDialog(
  context,
  icon: Icons.restore,
  title: '上次的步行没有正常结束',
  message: '$startedAt 开始的记录在 $distance 处中断，App 被系统关闭。中断前的轨迹已经保存。',
  confirmLabel: '继续记录',
  cancelLabel: '结束并保存',
);

/// Snackbar 助手：统一样式。
extension WalkSnack on ScaffoldMessengerState {
  void showWalkSnack(
    String message, {
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 6),
  }) {
    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        duration: duration,
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
  }

  /// 疑似乘车：速度连续 60 秒 > 12 km/h 且步频、冲击都低。
  void showRideDetected({
    required String detail,
    required String cutAt,
    required VoidCallback onCut,
  }) => showWalkSnack(
    '$detail，可能在乘车。要从 $cutAt 处截断吗？',
    icon: Icons.directions_bus_outlined,
    actionLabel: '截断',
    onAction: onCut,
    duration: const Duration(seconds: 12),
  );

  /// 识别为跑步，提供「改回」。
  void showRunDetected({required VoidCallback onRevert}) => showWalkSnack(
    '已识别为跑步，卡路里改按跑步 MET 计算',
    icon: Icons.directions_run,
    actionLabel: '改回',
    onAction: onRevert,
  );
}
