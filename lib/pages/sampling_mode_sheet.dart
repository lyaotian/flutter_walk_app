import 'package:material_ui/material_ui.dart';

import '../location/sampling_mode.dart';
import '../location/sampling_mode_settings.dart';

/// 每个采集精度模式的图标。记录页的按钮、选择面板、设置页共用这一份。
///
/// 高精度不用 gps_fixed：记录页上的「GPS ±5 m」状态标签已经在用它，
/// 两个长得一样容易混淆。
IconData samplingModeIcon(WalkSamplingMode mode) => switch (mode) {
  WalkSamplingMode.saver => Icons.battery_saver,
  WalkSamplingMode.standard => Icons.speed,
  WalkSamplingMode.precise => Icons.track_changes,
};

/// 选择采集精度的底部面板。点选一项后立即关闭并返回；点到外面返回 null。
Future<WalkSamplingMode?> showSamplingModeSheet(
  BuildContext context, {
  required WalkSamplingMode current,
}) {
  return showModalBottomSheet<WalkSamplingMode>(
    context: context,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final text = Theme.of(ctx).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
                child: Text('采集精度', style: text.titleLarge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  '修改后，下次开始或继续记录时生效。',
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
              for (final mode in WalkSamplingMode.values)
                ListTile(
                  key: Key('samplingMode_${mode.name}'),
                  selected: mode == current,
                  leading: Icon(samplingModeIcon(mode)),
                  title: Text(mode.label),
                  subtitle: Text(mode.description),
                  trailing: mode == current ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(ctx).pop(mode),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Text(
                  '高精度模式下的传感器联动、电量低时自动切换省电模式，要等后续版本。',
                  style: text.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// 弹出选择面板并保存。返回错误提示；成功或取消返回 null。
/// 调用方拿到非空结果后，自己决定怎么展示（比如 Snackbar）。
Future<String?> chooseSamplingMode(
  BuildContext context,
  SamplingModeSettings settings,
) async {
  final chosen = await showSamplingModeSheet(context, current: settings.mode);
  if (chosen == null) return null;
  try {
    await settings.setMode(chosen);
    return null;
  } catch (error) {
    return '保存采集精度失败：$error';
  }
}
