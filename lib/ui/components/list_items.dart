import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'chips.dart';

/// 历史记录卡片。
/// 缩略轨迹由调用方通过 [thumbnail] 传入（自绘或地图快照），这里只负责布局。
/// 左滑出现删除：用 [Dismissible]，删除前由 [onDelete] 返回 true 才真正移除。
class WalkHistoryCard extends StatelessWidget {
  const WalkHistoryCard({
    super.key,
    required this.dateLabel,
    required this.title,
    required this.type,
    required this.distanceKm,
    required this.duration,
    required this.kcal,
    required this.thumbnail,
    this.recovered = false,
    this.onTap,
    this.onDelete,
    this.onMore,
  });

  /// 例如 "12月15日 周二 · 18:12"
  final String dateLabel;
  final String title;
  final WalkActivityType type;
  final double distanceKm;
  final Duration duration;
  final int kcal;
  final Widget thumbnail;

  /// 异常退出后恢复的记录（status = recovered）
  final bool recovered;
  final VoidCallback? onTap;
  final Future<bool> Function()? onDelete;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final num = TextStyle(
      fontFeatures: const [FontFeature.tabularFigures()],
      color: cs.onSurfaceVariant,
      fontSize: 12,
    );
    final bold = num.copyWith(
      color: cs.onSurface,
      fontWeight: FontWeight.w500,
      fontSize: 15,
    );

    final card = Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(WalkRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(WalkRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(WalkRadius.md),
                child: SizedBox(
                  width: WalkSize.historyThumb,
                  height: WalkSize.historyThumb,
                  child: thumbnail,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: text.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(title, style: text.titleMedium),
                        WalkTypeTag(type: type),
                        if (recovered) const WalkBadge('已恢复'),
                      ],
                    ),
                    const SizedBox(height: 7),
                    // 窄屏、长时长（如 1:52:30）或系统字体放大时，
                    // 这一行整体缩小以放进一行，而不是溢出
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(distanceKm.toStringAsFixed(2), style: bold),
                          Text(' km', style: num),
                          const SizedBox(width: 12),
                          Text(_fmt(duration), style: bold),
                          const SizedBox(width: 12),
                          Text('$kcal', style: bold),
                          Text(' kcal', style: num),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (onMore != null)
                IconButton(
                  onPressed: onMore,
                  icon: const Icon(Icons.more_vert),
                  color: cs.onSurfaceVariant,
                  tooltip: '更多',
                ),
            ],
          ),
        ),
      ),
    );

    if (onDelete == null) return card;
    return Dismissible(
      key: ValueKey('$dateLabel$title'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onDelete!(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 28),
        decoration: BoxDecoration(
          color: cs.error,
          borderRadius: BorderRadius.circular(WalkRadius.lg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete, color: cs.onError),
            const SizedBox(height: 4),
            Text('删除', style: text.labelMedium?.copyWith(color: cs.onError)),
          ],
        ),
      ),
      child: card,
    );
  }

  static String _fmt(Duration d) {
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '${d.inMinutes}:$s';
  }
}

/// 历史列表按月分组的标题：月份 + 当月合计。
class WalkGroupHeader extends StatelessWidget {
  const WalkGroupHeader({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(title, style: text.titleSmall?.copyWith(color: cs.primary)),
          if (trailing != null)
            Text(
              trailing!,
              style: text.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w400,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}

/// 设置页的分组小标题。
class WalkSettingsSection extends StatelessWidget {
  const WalkSettingsSection(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

/// 设置页列表项：图标 + 标题 + 说明 + 尾部（开关 / 箭头 / 状态 / 按钮）。
class WalkSettingsTile extends StatelessWidget {
  const WalkSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// 红色，用于「清除所有数据」
  final bool danger;

  /// 开关
  factory WalkSettingsTile.toggle({
    Key? key,
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => WalkSettingsTile(
    key: key,
    icon: icon,
    title: title,
    subtitle: subtitle,
    trailing: Switch(value: value, onChanged: onChanged),
    onTap: () => onChanged(!value),
  );

  /// 右箭头
  factory WalkSettingsTile.navigate({
    Key? key,
    required IconData icon,
    required String title,
    String? subtitle,
    String? value,
    VoidCallback? onTap,
  }) => WalkSettingsTile(
    key: key,
    icon: icon,
    title: title,
    subtitle: subtitle,
    onTap: onTap,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null)
          Padding(padding: const EdgeInsets.only(right: 4), child: Text(value)),
        const Icon(Icons.chevron_right),
      ],
    ),
  );

  /// 权限状态：已允许 / 未授权
  factory WalkSettingsTile.permission({
    Key? key,
    required IconData icon,
    required String title,
    String? subtitle,
    required bool granted,
    VoidCallback? onOpenSettings,
  }) => WalkSettingsTile(
    key: key,
    icon: icon,
    title: title,
    subtitle: subtitle,
    trailing: granted
        ? const _GrantedMark()
        : OutlinedButton(
            onPressed: onOpenSettings,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: const Text('去设置'),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = danger ? cs.error : cs.onSurface;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WalkSize.listItem),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 20, 10),
          child: Row(
            children: [
              Icon(icon, color: danger ? cs.error : cs.onSurfaceVariant),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.bodyLarge?.copyWith(color: color)),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: text.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                DefaultTextStyle.merge(
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  child: IconTheme.merge(
                    data: IconThemeData(color: cs.onSurfaceVariant),
                    child: trailing!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GrantedMark extends StatelessWidget {
  const _GrantedMark();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle, size: 18, color: cs.primary),
        const SizedBox(width: 4),
        Text(
          '已允许',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: cs.primary, fontSize: 13),
        ),
      ],
    );
  }
}
