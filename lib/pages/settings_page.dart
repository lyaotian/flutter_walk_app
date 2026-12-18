import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/walk_data.dart';
import '../domain/calories.dart';
import '../domain/profile_form.dart';
import '../location/battery_optimization.dart';
import '../location/location_permission.dart';
import '../location/notification_permission.dart';
import '../location/sampling_mode_settings.dart';
import '../ui/components/components.dart';
import 'onboarding_page.dart';
import 'profile_edit_dialog.dart';
import 'sampling_mode_sheet.dart';

/// 设置页（设计文档 7.2 第 5 项）。
///
/// 这一版只做现在就能真正生效的部分：
/// - 个人资料：体重（必填，用来估算卡路里）、身高、年龄、性别；
/// - 权限状态：位置、通知；
/// - 数据采集：采集精度（省电 / 标准 / 高精度）；
/// - 数据：本机记录数量、清除所有记录。
///
/// 依赖还没开发的功能（单位切换、噪音、气温、自动判断步行/跑步、
/// 跨午夜拆分、数据导出）放在底部，灰色显示「后续版本」，不会误导用户去点。
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.data,
    required this.notifications,
    required this.locations,
    required this.samplingMode,
    required this.onDataChanged,
    this.battery,
  });

  final WalkData data;
  final WalkNotificationPermission notifications;
  final WalkLocationPermission locations;
  final SamplingModeSettings samplingMode;

  /// 清除记录后通知其他页面重新读取数据库
  final VoidCallback onDataChanged;

  /// Android 电池优化。为 null 或查不到时不显示这一行
  final WalkBatteryOptimization? battery;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  UserProfileData? _profile;
  int _recordCount = 0;
  bool _loaded = false;
  bool _clearing = false;
  Object? _error;
  WalkLocationStatus? _location;
  WalkNotificationStatus? _notification;
  WalkBatteryStatus? _battery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.samplingMode.addListener(_onSamplingModeChanged);
    unawaited(_load());
  }

  void _onSamplingModeChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pickSamplingMode() async {
    final error = await chooseSamplingMode(context, widget.samplingMode);
    if (error != null && mounted) _snack(error);
  }

  @override
  void dispose() {
    widget.samplingMode.removeListener(_onSamplingModeChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 从系统设置页回来时，重新读取权限状态
    if (state == AppLifecycleState.resumed) {
      unawaited(_loadPermissions());
    }
  }

  Future<void> _load() async {
    try {
      final profile = await widget.data.profile.get();
      final count = await widget.data.maintenance.finishedSessionCount();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _recordCount = count;
        _loaded = true;
        _error = null;
      });
    } catch (error, stack) {
      debugPrint('设置加载失败：$error\n$stack');
      if (mounted) setState(() => _error = error);
    }
    await _loadPermissions();
  }

  /// 权限读取失败不影响其他设置。
  Future<void> _loadPermissions() async {
    try {
      final location = await widget.locations.check();
      final notification = await widget.notifications.check();
      if (!mounted) return;
      setState(() {
        _location = location;
        _notification = notification;
      });
    } catch (error) {
      debugPrint('读取权限状态失败：$error');
    }
    final battery = widget.battery;
    if (battery != null) {
      final status = await battery.check();
      if (mounted) setState(() => _battery = status);
    }
  }

  Future<void> _fixBattery() async {
    final battery = widget.battery;
    if (battery == null) return;
    final status = await battery.request();
    if (!mounted) return;
    setState(() => _battery = status);
    if (status == WalkBatteryStatus.unsupported) {
      await battery.openSettings();
    }
  }

  /// 重新走一遍首次引导。引导里可能改了体重，回来后重新读取。
  Future<void> _openOnboarding() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => OnboardingPage(
          profile: widget.data.profile,
          locations: widget.locations,
          battery: widget.battery,
          onDone: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
    if (mounted) await _load();
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showWalkSnack(message);

  // ---- 个人资料 ----

  Future<void> _editProfile() async {
    final result = await showDialog<UserProfileData>(
      context: context,
      builder: (_) => ProfileEditDialog(initial: _profile),
    );
    if (result == null || !mounted) return;
    try {
      await widget.data.profile.save(result);
    } catch (error) {
      if (mounted) _snack('保存失败：$error');
      return;
    }
    if (!mounted) return;
    setState(() => _profile = result);
    _snack('个人资料已保存');
  }

  // ---- 权限 ----

  Future<void> _fixLocation() async {
    try {
      if (_location == WalkLocationStatus.denied) {
        final status = await widget.locations.request();
        if (mounted) setState(() => _location = status);
      } else {
        await widget.locations.openSettings();
      }
    } catch (error) {
      if (mounted) _snack('无法处理位置权限：$error');
    }
  }

  Future<void> _fixNotification() async {
    try {
      if (_notification == WalkNotificationStatus.denied) {
        final status = await widget.notifications.request();
        if (mounted) setState(() => _notification = status);
      } else {
        await widget.notifications.openSettings();
      }
    } catch (error) {
      if (mounted) _snack('无法处理通知权限：$error');
    }
  }

  // ---- 数据 ----

  Future<void> _clearAll() async {
    if (_clearing) return;
    try {
      // 正在记录或有没结束的记录时不能清除，否则会把进行中的记录删掉
      final unfinished = await widget.data.sessions.findUnfinished();
      if (!mounted) return;
      if (unfinished.isNotEmpty) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.info_outline),
            title: const Text('现在不能清除'),
            content: const Text('有一条记录还没有结束。请先回到「记录」页结束这次步行，再清除数据。'),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('知道了'),
              ),
            ],
          ),
        );
        return;
      }
      final confirmed = await showWalkDialog(
        context,
        icon: Icons.delete_forever_outlined,
        title: '清除所有记录？',
        message: '将删除 $_recordCount 条记录的轨迹、统计和历史，无法恢复。个人资料会保留。',
        confirmLabel: '清除',
        cancelLabel: '取消',
      );
      if (confirmed != true || !mounted) return;

      setState(() => _clearing = true);
      await widget.data.maintenance.clearAllRecords();
      final count = await widget.data.maintenance.finishedSessionCount();
      if (!mounted) return;
      setState(() => _recordCount = count);
      widget.onDataChanged();
      _snack('已清除所有记录');
    } on StateError catch (error) {
      if (mounted) _snack('无法清除：${error.message}');
    } catch (error) {
      if (mounted) _snack('清除失败：$error');
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  // ---- 界面 ----

  String _locationSubtitle(WalkLocationStatus? s) => switch (s) {
    null => '检查中…',
    WalkLocationStatus.always => '始终允许',
    WalkLocationStatus.whileInUse => '使用期间允许 · 记录时会在后台继续定位',
    WalkLocationStatus.denied => '未授权，无法记录轨迹',
    WalkLocationStatus.permanentlyDenied => '已被拒绝，需要在系统设置里允许',
    WalkLocationStatus.serviceOff => '设备的定位服务已关闭',
  };

  String _notificationSubtitle(WalkNotificationStatus? s) => switch (s) {
    null => '检查中…',
    WalkNotificationStatus.granted => '已允许 · 记录时通知栏会显示「正在记录」',
    WalkNotificationStatus.denied => '未授权，切到后台后通知栏不会显示记录状态',
    WalkNotificationStatus.permanentlyDenied => '已被拒绝，需要在系统设置里允许',
  };

  Widget _permissionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool? granted,
    required bool canRequest,
    required VoidCallback onFix,
  }) {
    if (granted == null) {
      return WalkSettingsTile(icon: icon, title: title, subtitle: subtitle);
    }
    if (granted) {
      return WalkSettingsTile.permission(
        icon: icon,
        title: title,
        subtitle: subtitle,
        granted: true,
      );
    }
    return WalkSettingsTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: OutlinedButton(
        onPressed: onFix,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Text(canRequest ? '允许' : '去设置'),
      ),
    );
  }

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        height: 1.5,
      ),
    ),
  );

  /// 还没开发的功能：灰色，不可点，写明现在的行为。
  Widget _planned(IconData icon, String title, String subtitle) => Opacity(
    opacity: 0.55,
    child: WalkSettingsTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: const Text('后续版本'),
    ),
  );

  Widget _weightPrompt() {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer,
        borderRadius: BorderRadius.circular(WalkRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '还没有设置体重',
            style: text.titleSmall?.copyWith(color: cs.onTertiaryContainer),
          ),
          const SizedBox(height: 4),
          Text(
            '卡路里目前按 ${kDefaultWeightKg.round()} kg 估算。填写体重后，新的记录会按你的体重计算。',
            style: text.bodySmall?.copyWith(
              color: cs.onTertiaryContainer,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _editProfile, child: const Text('设置体重')),
        ],
      ),
    );
  }

  Widget _profileSummary(UserProfileData p) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget cell(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium,
          ),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(WalkRadius.xl),
      ),
      child: Row(
        children: [
          cell('体重', '${fmtNumber1(p.weightKg)} kg'),
          cell(
            '身高',
            p.heightCm == null ? '—' : '${fmtNumber1(p.heightCm!)} cm',
          ),
          cell('年龄', p.age == null ? '—' : '${p.age} 岁'),
          cell('性别', sexLabel(p.sex)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = _profile;

    Widget body;
    if (!_loaded) {
      body = _error == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '设置加载失败：$_error',
                  style: text.bodyMedium?.copyWith(color: cs.error),
                ),
              ),
            );
    } else {
      body = ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const WalkSettingsSection('个人资料'),
          if (p == null)
            _weightPrompt()
          else ...[
            _profileSummary(p),
            WalkSettingsTile.navigate(
              icon: Icons.edit_outlined,
              title: '编辑个人资料',
              subtitle: '体重用于估算卡路里，其余选填',
              onTap: _editProfile,
            ),
            _note('修改体重只影响之后的新记录，已有记录保留当时的体重。'),
          ],
          const WalkSettingsSection('权限状态'),
          _permissionTile(
            icon: Icons.location_on_outlined,
            title: '位置',
            subtitle: _locationSubtitle(_location),
            granted: _location?.isGranted,
            canRequest: _location == WalkLocationStatus.denied,
            onFix: () => unawaited(_fixLocation()),
          ),
          _permissionTile(
            icon: Icons.notifications_outlined,
            title: '通知',
            subtitle: _notificationSubtitle(_notification),
            granted: _notification == null
                ? null
                : _notification == WalkNotificationStatus.granted,
            canRequest: _notification == WalkNotificationStatus.denied,
            onFix: () => unawaited(_fixNotification()),
          ),
          if (_battery == WalkBatteryStatus.unrestricted ||
              _battery == WalkBatteryStatus.restricted)
            _permissionTile(
              icon: Icons.battery_charging_full,
              title: '电池优化',
              subtitle: _battery == WalkBatteryStatus.unrestricted
                  ? '不受限制 · 锁屏后记录不容易被系统停掉'
                  : '受系统省电限制，锁屏后记录可能被停掉',
              granted: _battery == WalkBatteryStatus.unrestricted,
              canRequest: true,
              onFix: () => unawaited(_fixBattery()),
            ),
          const WalkSettingsSection('数据采集'),
          WalkSettingsTile.navigate(
            icon: samplingModeIcon(widget.samplingMode.mode),
            title: '采集精度',
            subtitle: widget.samplingMode.mode.description,
            value: widget.samplingMode.mode.label,
            onTap: () => unawaited(_pickSamplingMode()),
          ),
          _note('修改后，下次开始或继续记录时生效。'),
          const WalkSettingsSection('数据'),
          WalkSettingsTile(
            icon: Icons.storage_outlined,
            title: '本机记录',
            subtitle: '$_recordCount 条记录 · 仅保存在这台手机里',
          ),
          WalkSettingsTile(
            icon: Icons.delete_forever_outlined,
            title: '清除所有记录',
            subtitle: _recordCount == 0 ? '没有可清除的记录' : '删除全部轨迹和统计，无法恢复。个人资料会保留',
            danger: true,
            onTap: _recordCount == 0 || _clearing
                ? null
                : () => unawaited(_clearAll()),
          ),
          const WalkSettingsSection('更多设置（后续版本）'),
          _planned(Icons.straighten, '单位', '公制 / 英制。目前统一使用公制'),
          _planned(Icons.auto_mode, '自动判断步行/跑步', '目前所有记录都按步行计算'),
          _planned(Icons.graphic_eq, '噪音分贝', '需要麦克风权限，只存分贝值，不录音'),
          _planned(Icons.device_thermostat, '气温', '需要联网获取所在区域的天气'),
          _planned(Icons.bedtime_outlined, '跨午夜的步行', '目前整次记录归属开始的那一天'),
          _planned(Icons.download_outlined, '导出数据', 'GPX / CSV'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text(
              '记录和个人资料只保存在这台手机里，不会上传。地图底图需要联网加载。',
              style: text.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
          const WalkSettingsSection('帮助'),
          WalkSettingsTile.navigate(
            icon: Icons.help_outline,
            title: '重新查看使用引导',
            subtitle: '权限说明、体重和电池优化',
            onTap: () => unawaited(_openOnboarding()),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: SafeArea(top: false, child: body),
    );
  }
}
