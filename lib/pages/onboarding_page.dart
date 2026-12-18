import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/repo/repositories.dart';
import '../domain/profile_form.dart';
import '../location/battery_optimization.dart';
import '../location/location_permission.dart';
import '../onboarding/onboarding_content.dart';
import '../ui/components/components.dart';
import '../ui/components/onboarding_art.dart';
import '../ui/components/weight_ruler.dart';

/// 首次引导：权限说明 → 体重 →（Android）电池白名单。
///
/// - 第一步只请求位置权限，其他权限用到时再请求；「稍后」可以跳过；
/// - 第二步体重必填（刻度尺总有一个值），身高、年龄、性别选填；
/// - 第三步请求「不受电池优化限制」，可以跳过。
///
/// 可以左右滑动切换上一步 / 下一步：
/// - 从权限页往后滑，等于点「稍后」（不请求权限）；
/// - 从体重页往后滑，和点「下一步」一样先保存体重，选填项有错时退回体重页；
/// - 最后一页再往后滑不会完成引导，要点按钮。
///
/// 也从设置页「重新查看使用引导」打开，这时 [onDone] 负责关掉页面。
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.profile,
    required this.locations,
    required this.onDone,
    this.battery,
    this.android,
  });

  final ProfileRepository profile;
  final WalkLocationPermission locations;

  /// 为 null 时没有电池白名单这一步
  final WalkBatteryOptimization? battery;

  /// 走完最后一步时调用
  final VoidCallback onDone;

  /// 不传时按当前平台判断（测试时可以指定）
  final bool? android;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with WidgetsBindingObserver {
  late final bool _android =
      widget.android ?? defaultTargetPlatform == TargetPlatform.android;
  late final List<OnboardingStep> _steps = onboardingSteps(
    android: _android && widget.battery != null,
  );
  late final List<OnboardingPermissionItem> _items = onboardingPermissionItems(
    android: _android,
  );

  int _index = 0;
  bool _busy = false;

  final PageController _pages = PageController();

  /// 按钮触发的翻页动画进行中：这期间的 onPageChanged 不当作用户滑动
  bool _animating = false;

  static const Duration _pageDuration = Duration(milliseconds: 250);
  WalkLocationStatus? _location;
  WalkBatteryStatus? _battery;

  UserProfileData? _current;
  double _weight = kOnboardingDefaultWeightKg;
  bool _weightTouched = false;
  final TextEditingController _height = TextEditingController();
  final TextEditingController _age = TextEditingController();
  Sex? _sex;
  String? _heightError;
  String? _ageError;

  OnboardingStep get _step => _steps[_index];
  bool get _isLast => _index == _steps.length - 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadLocation());
    unawaited(_loadBattery());
    unawaited(_loadProfile());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pages.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  /// 从系统设置回来时重新读取权限状态。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_loadLocation());
      unawaited(_loadBattery());
    }
  }

  Future<void> _loadLocation() async {
    try {
      final s = await widget.locations.check();
      if (mounted) setState(() => _location = s);
    } catch (error) {
      debugPrint('引导：读取位置权限失败：$error');
    }
  }

  Future<void> _loadBattery() async {
    final battery = widget.battery;
    if (battery == null || !_steps.contains(OnboardingStep.battery)) return;
    final s = await battery.check();
    if (mounted) setState(() => _battery = s);
  }

  Future<void> _loadProfile() async {
    try {
      final p = await widget.profile.get();
      if (!mounted || p == null) return;
      setState(() {
        _current = p;
        if (!_weightTouched) _weight = clampWeightKg(p.weightKg);
        if (_height.text.isEmpty && p.heightCm != null) {
          _height.text = fmtNumber1(p.heightCm!);
        }
        if (_age.text.isEmpty && p.age != null) _age.text = '${p.age}';
        _sex ??= p.sex;
      });
    } catch (error) {
      debugPrint('引导：读取个人资料失败：$error');
    }
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showWalkSnack(message);

  void _next() {
    if (_isLast) {
      widget.onDone();
      return;
    }
    unawaited(_goTo(_index + 1));
  }

  void _back() {
    if (_index > 0) unawaited(_goTo(_index - 1));
  }

  /// 用动画翻到第 [i] 页。系统开了「减少动态效果」时直接跳过去。
  Future<void> _goTo(int i) async {
    if (i < 0 || i >= _steps.length || !mounted) return;
    setState(() => _index = i);
    if (!_pages.hasClients) return;
    _animating = true;
    try {
      if (MediaQuery.of(context).disableAnimations) {
        _pages.jumpToPage(i);
      } else {
        await _pages.animateToPage(
          i,
          duration: _pageDuration,
          curve: Curves.easeOutCubic,
        );
      }
    } finally {
      _animating = false;
    }
  }

  /// 用户左右滑动翻了页。
  void _onPageChanged(int i) {
    if (_animating || i == _index) return;
    final from = _index;
    setState(() => _index = i);
    // 从体重页往后滑：先保存，失败就退回体重页
    if (i > from && _steps[from] == OnboardingStep.weight) {
      unawaited(_saveWeightOnSwipe(from));
    }
  }

  Future<void> _saveWeightOnSwipe(int weightIndex) async {
    if (_busy) return;
    setState(() => _busy = true);
    bool ok;
    try {
      ok = await _saveWeight();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!ok && mounted) await _goTo(weightIndex);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------- 第一步：权限 ----------------

  Future<void> _onLocationPrimary() => _run(() async {
    final s = _location;
    if (s != null && s.isGranted) {
      _next();
      return;
    }
    try {
      if (s == WalkLocationStatus.permanentlyDenied ||
          s == WalkLocationStatus.serviceOff) {
        // 系统不会再弹授权框，只能去设置；回来时会重新检查
        await widget.locations.openSettings();
        return;
      }
      final result = await widget.locations.request();
      if (!mounted) return;
      setState(() => _location = result);
      if (!result.isGranted) {
        _snack('没有位置权限时无法记录轨迹，可以之后在设置里打开');
      }
    } catch (error) {
      if (mounted) _snack('无法请求位置权限：$error');
    }
    if (mounted) _next();
  });

  // ---------------- 第二步：体重 ----------------

  void _setWeight(double v) => setState(() {
    _weightTouched = true;
    _weight = v;
  });

  Future<void> _onWeightNext() => _run(() async {
    if (await _saveWeight() && mounted) _next();
  });

  /// 校验选填项并保存资料。返回 false 表示有错或保存失败（已提示），停在体重页。
  Future<bool> _saveWeight() async {
    final heightError = validateHeight(_height.text);
    final ageError = validateAge(_age.text);
    setState(() {
      _heightError = heightError;
      _ageError = ageError;
    });
    if (heightError != null || ageError != null) return false;
    final profile = applyProfileEdit(
      _current,
      weightKg: clampWeightKg(_weight),
      heightCm: parseNumber(_height.text),
      age: parseInteger(_age.text),
      sex: _sex,
    );
    try {
      await widget.profile.save(profile);
    } catch (error) {
      if (mounted) _snack('保存失败：$error');
      return false;
    }
    _current = profile;
    return true;
  }

  // ---------------- 第三步：电池 ----------------

  Future<void> _onBatteryPrimary() => _run(() async {
    final battery = widget.battery;
    if (battery != null && _battery != WalkBatteryStatus.unrestricted) {
      final s = await battery.request();
      if (mounted) setState(() => _battery = s);
    }
    if (mounted) _next();
  });

  // ---------------- 界面（照设计稿「首次引导 1~3 / 3」） ----------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // 从设置页打开时，第一页左上角是关闭
    final canClose = Navigator.of(context).canPop();
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _steps.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, i) => _page(i, cs, text, canClose),
                ),
              ),
              _footer(cs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(int i, ColorScheme cs, TextTheme text, bool canClose) {
    final step = _steps[i];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (i == 0 && canClose)
            _topButton(const CloseButton())
          else if (step == OnboardingStep.weight)
            _topButton(
              IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: '上一步',
                color: cs.onSurface,
                onPressed: _busy ? null : _back,
              ),
            ),
          switch (step) {
            OnboardingStep.permissions => _permissionsStep(cs, text),
            OnboardingStep.weight => _weightStep(cs, text),
            OnboardingStep.battery => _batteryStep(cs, text),
          },
        ],
      ),
    );
  }

  /// 左上角的返回 / 关闭：和设计稿一样往左对齐到页边
  Widget _topButton(Widget button) => Transform.translate(
    offset: const Offset(-12, 0),
    child: button,
  );

  Widget _title(TextTheme text, String title, {double top = 14}) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 8),
    child: Text(
      title,
      style: text.headlineSmall?.copyWith(
        fontSize: 26,
        height: 1.3,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.26,
      ),
    ),
  );

  Widget _paragraph(ColorScheme cs, TextTheme text, String body) => Text(
    body,
    style: text.bodyMedium?.copyWith(
      fontSize: 14,
      height: 1.6,
      color: cs.onSurfaceVariant,
    ),
  );

  /// 底部：左边步骤圆点，右边按钮
  Widget _footer(ColorScheme cs) {
    final Widget? secondary;
    final Widget primary;
    switch (_step) {
      case OnboardingStep.permissions:
        secondary = TextButton(
          onPressed: _busy ? null : _next,
          child: const Text('稍后'),
        );
        primary = FilledButton(
          onPressed: _busy ? null : () => unawaited(_onLocationPrimary()),
          child: Text(locationActionLabel(_location)),
        );
      case OnboardingStep.weight:
        secondary = null;
        primary = FilledButton(
          onPressed: _busy ? null : () => unawaited(_onWeightNext()),
          child: Text(_isLast ? '完成' : '下一步'),
        );
      case OnboardingStep.battery:
        secondary = TextButton(
          onPressed: _busy ? null : _next,
          child: const Text('跳过'),
        );
        primary = FilledButton(
          onPressed: _busy ? null : () => unawaited(_onBatteryPrimary()),
          child: Text(
            _battery == WalkBatteryStatus.unrestricted ? '完成' : '去设置',
          ),
        );
    }
    return ColoredBox(
      color: cs.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Row(
          children: [
            _StepDots(index: _index, count: _steps.length),
            const Spacer(),
            ?secondary,
            const SizedBox(width: 4),
            primary,
          ],
        ),
      ),
    );
  }

  // ---- 权限行（第 1、3 步共用，对应设计稿的 .perm） ----

  Widget _row(
    ColorScheme cs,
    TextTheme text, {
    required IconData icon,
    required String title,
    required String body,
    String? tag,
    bool optional = false,
    bool granted = false,
    bool last = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: last
          ? null
          : Border(bottom: BorderSide(color: cs.outlineVariant)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: optional ? cs.tertiaryContainer : cs.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 22,
            color: optional ? cs.onTertiaryContainer : cs.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: text.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (tag != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: cs.outlineVariant),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: text.labelSmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (granted)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 16, color: cs.primary),
                        const SizedBox(width: 3),
                        Text(
                          '已允许',
                          style: text.labelSmall?.copyWith(color: cs.primary),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: text.bodySmall?.copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ---- 第一步 ----

  IconData _iconOf(OnboardingPermissionKind k) => switch (k) {
    OnboardingPermissionKind.location => Icons.location_on,
    OnboardingPermissionKind.motion => Icons.directions_walk,
    OnboardingPermissionKind.microphone => Icons.mic_none,
    OnboardingPermissionKind.notification => Icons.notifications_none,
  };

  Widget _permissionsStep(ColorScheme cs, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const WalkOnboardingArt(OnboardingArt.route),
      _title(text, '开始之前，先说明要用到哪些权限'),
      _paragraph(
        cs,
        text,
        '数据只存在这台手机里，不上传。除了位置，拒绝任何一项都不影响记录轨迹，只会少一类数据。',
      ),
      const SizedBox(height: 8),
      for (var i = 0; i < _items.length; i++)
        _row(
          cs,
          text,
          icon: _iconOf(_items[i].kind),
          title: _items[i].title,
          tag: _items[i].tag,
          body: _items[i].description,
          optional: _items[i].kind == OnboardingPermissionKind.microphone,
          granted:
              _items[i].kind == OnboardingPermissionKind.location &&
              (_location?.isGranted ?? false),
          last: i == _items.length - 1,
        ),
    ],
  );

  // ---- 第二步 ----

  Widget _label(ColorScheme cs, TextTheme text, String s) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(
      s,
      style: text.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: cs.onSurfaceVariant,
      ),
    ),
  );

  Widget _weightStep(ColorScheme cs, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title(text, '填写体重，用来估算卡路里', top: 4),
      _paragraph(
        cs,
        text,
        '卡路里 = MET × 体重 × 移动时间。身高、年龄、性别是选填，后续用于更细的估算。',
      ),
      const SizedBox(height: 22),
      Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                fmtWeightKg(_weight),
                key: const Key('onboardingWeight'),
                style: WalkType.metricXXL.copyWith(color: cs.onSurface),
              ),
              const SizedBox(width: 6),
              Text(
                'kg',
                style: text.titleLarge?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      // 刻度尺和设计稿一样撑满屏幕宽度（伸出页边距 24）
      LayoutBuilder(
        builder: (context, c) => SizedBox(
          height: 64,
          child: OverflowBox(
            minWidth: c.maxWidth + 48,
            maxWidth: c.maxWidth + 48,
            child: WalkWeightRuler(
              value: _weight,
              min: kMinWeightKg,
              max: kMaxWeightKg,
              onChanged: _setWeight,
            ),
          ),
        ),
      ),
      _label(cs, text, '选填'),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              key: const Key('onboardingHeight'),
              controller: _height,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '身高',
                suffixText: 'cm',
                errorText: _heightError,
                errorMaxLines: 2,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              key: const Key('onboardingAge'),
              controller: _age,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '年龄',
                suffixText: '岁',
                errorText: _ageError,
                errorMaxLines: 2,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
      _label(cs, text, '性别'),
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<Sex>(
          emptySelectionAllowed: true,
          segments: const [
            ButtonSegment(value: Sex.male, label: Text('男')),
            ButtonSegment(value: Sex.female, label: Text('女')),
            ButtonSegment(value: Sex.undisclosed, label: Text('不透露')),
          ],
          selected: _sex == null ? <Sex>{} : <Sex>{_sex!},
          onSelectionChanged: (s) =>
              setState(() => _sex = s.isEmpty ? null : s.first),
        ),
      ),
    ],
  );

  // ---- 第三步 ----

  Widget _batteryStep(ColorScheme cs, TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const WalkOnboardingArt(OnboardingArt.battery),
      _title(text, '让记录在锁屏后也不中断'),
      _paragraph(
        cs,
        text,
        '部分 Android 机型会在后台自动关闭 App 来省电，导致轨迹断掉。把「步行记录」加入电池优化白名单，可以大幅减少这种情况。',
      ),
      const SizedBox(height: 14),
      _row(
        cs,
        text,
        icon: Icons.battery_charging_full,
        title: '不限制后台活动',
        body: '系统会弹出一个确认框，选「允许」即可。记录时仍会显示常驻通知。',
        granted: _battery == WalkBatteryStatus.unrestricted,
      ),
      _row(
        cs,
        text,
        icon: Icons.restore,
        title: '即使中断也能恢复',
        body: '万一被系统关闭，下次打开会提示继续记录，已保存的轨迹不会丢。',
        last: true,
      ),
      const SizedBox(height: 8),
      Text(
        '有些手机厂商还有自己的后台管理（如「自启动」「后台高耗电」），需要另外在系统设置里允许。',
        style: text.bodySmall?.copyWith(
          fontSize: 12,
          height: 1.5,
          color: cs.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// 步骤圆点：当前一步是加长的主色条。
class _StepDots extends StatelessWidget {
  const _StepDots({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      key: ValueKey('onboarding-step-${index + 1}-of-$count'),
      label: '第 ${index + 1} 步，共 $count 步',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: i == index ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? cs.primary : cs.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
