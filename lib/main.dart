import 'dart:async';

import 'package:flutter/foundation.dart'
    show
        Listenable,
        ValueNotifier,
        debugPrint,
        defaultTargetPlatform,
        TargetPlatform;
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models.dart';
import 'data/walk_data.dart';
import 'domain/calories.dart';
import 'domain/formatters.dart';
import 'domain/recording_session.dart';
import 'domain/recovery.dart';
import 'domain/time_zone_utils.dart';
import 'live_activity/live_activity_bridge.dart';
import 'location/battery_optimization.dart';
import 'location/location_permission.dart';
import 'location/notification_permission.dart';
import 'location/walk_gps_tracker.dart';
import 'location/sampling_mode_settings.dart';
import 'onboarding/onboarding_settings.dart';
import 'pages/history_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/sampling_mode_sheet.dart';
import 'pages/session_detail_page.dart';
import 'pages/settings_page.dart';
import 'pages/stats_page.dart';
import 'ui/components/components.dart';
import 'ui/replay/map_adapter.dart';
import 'ui/replay/map_follow_mode.dart';
import 'ui/replay/maplibre_live_map.dart';
import 'ui/replay/maplibre_replay_adapter.dart';
import 'widget/widget_bridge.dart';
import 'widget/widget_models.dart';
import 'widget/widget_sync.dart';

/// 正式环境的回放地图：MapLibre。
WalkMapAdapter _defaultReplayMap(WalkPalette palette) =>
    MapLibreReplayAdapter(palette: palette);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final samplingMode = SamplingModeSettings(
    const SharedPreferencesSamplingStorage(),
  );
  await samplingMode.load();
  final onboarding = OnboardingSettings(
    const SharedPreferencesOnboardingStorage(),
  );
  await onboarding.load();
  runApp(
    WalkApp(
      data: WalkData.open(),
      samplingMode: samplingMode,
      onboarding: onboarding,
    ),
  );
}

class WalkApp extends StatelessWidget {
  const WalkApp({
    super.key,
    required this.data,
    this.notifications = const SystemWalkNotificationPermission(),
    this.locations = const SystemWalkLocationPermission(),
    this.samplingMode,
    this.mapAdapterFactory = _defaultReplayMap,
    this.widgetBridge,
    this.battery = const SystemWalkBatteryOptimization(),
    this.onboarding,
    this.liveActivity,
  });

  final WalkData data;

  /// 通知权限。测试时可以换成假的实现。
  final WalkNotificationPermission notifications;

  /// 位置权限。测试时可以换成假的实现。
  final WalkLocationPermission locations;

  /// 采集精度。不传时使用只存在内存里的默认值（测试用）。
  final SamplingModeSettings? samplingMode;

  /// 记录详情里回放用的地图。测试时换成不依赖原生插件的画布地图。
  final WalkMapAdapterFactory mapAdapterFactory;

  /// 和桌面小组件通信。不传时用真实的原生通道（没有原生实现的环境会自动忽略）。
  final WalkWidgetBridge? widgetBridge;

  /// Android 电池优化白名单。测试时可以换成假的实现。
  final WalkBatteryOptimization battery;

  /// 首次引导是否完成。不传时不显示引导（测试用）。
  final OnboardingSettings? onboarding;

  /// iOS 灵动岛 / 锁屏实时活动。不传时用真实的原生通道（只在 iOS 上生效）。
  final WalkLiveActivityBridge? liveActivity;

  Widget _home() => WalkHomePage(
    data: data,
    notifications: notifications,
    locations: locations,
    samplingMode: samplingMode,
    mapAdapterFactory: mapAdapterFactory,
    widgetBridge: widgetBridge,
    battery: battery,
    liveActivity: liveActivity,
  );

  @override
  Widget build(BuildContext context) {
    final gate = onboarding;
    return MaterialApp(
      title: '步行记录',
      debugShowCheckedModeBanner: false,
      theme: buildWalkTheme(),
      home: gate == null
          ? _home()
          : ListenableBuilder(
              listenable: gate,
              builder: (context, _) => gate.completed
                  ? _home()
                  : OnboardingPage(
                      profile: data.profile,
                      locations: locations,
                      battery: battery,
                      onDone: () => unawaited(gate.markCompleted()),
                    ),
            ),
    );
  }
}

class WalkHomePage extends StatefulWidget {
  const WalkHomePage({
    super.key,
    required this.data,
    required this.notifications,
    required this.locations,
    required this.mapAdapterFactory,
    this.samplingMode,
    this.widgetBridge,
    this.battery,
    this.liveActivity,
  });

  final WalkData data;
  final WalkNotificationPermission notifications;
  final WalkLocationPermission locations;
  final SamplingModeSettings? samplingMode;
  final WalkMapAdapterFactory mapAdapterFactory;
  final WalkWidgetBridge? widgetBridge;

  /// 设置页显示电池优化状态用；为 null 时不显示
  final WalkBatteryOptimization? battery;

  final WalkLiveActivityBridge? liveActivity;

  @override
  State<WalkHomePage> createState() => _WalkHomePageState();
}

class _WalkHomePageState extends State<WalkHomePage> {
  WalkTab _tab = WalkTab.record;

  /// 记录结束、删除、恢复后加一，各页面监听它来重新读取数据库。
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  /// 传入的由调用方管理；没传时自己建一个内存版，并负责释放。
  late final SamplingModeSettings _samplingMode =
      widget.samplingMode ?? SamplingModeSettings(MemorySamplingStorage());

  /// 传入的由调用方管理；没传时自己建一个，并负责释放。
  late final WalkWidgetBridge _widgetBridge;
  late final WalkWidgetSync _widgetSync;

  @override
  void initState() {
    super.initState();
    _widgetBridge = widget.widgetBridge ?? MethodChannelWalkWidgetBridge();
    _widgetSync = WalkWidgetSync(
      bridge: _widgetBridge,
      stats: widget.data.stats,
      sessions: widget.data.sessions,
      liveActivity: widget.liveActivity ?? MethodChannelWalkLiveActivityBridge(),
    );
    // 记录结束、删除、清除之后，今日概览要跟着变
    _revision.addListener(_onDataRevision);
    // 启动时推一次：新放上桌面的小组件有数据，上次被系统杀掉后残留的「记录中」也在这里清掉
    unawaited(_widgetSync.refreshIdle());
  }

  void _onDataRevision() => unawaited(_widgetSync.refreshIdle());

  void _dataChanged() => _revision.value++;

  /// 小组件的按钮把 App 带到前台时：关掉设置页、详情页，回到记录页。
  void _focusRecord() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (_tab != WalkTab.record) setState(() => _tab = WalkTab.record);
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsPage(
          data: widget.data,
          notifications: widget.notifications,
          locations: widget.locations,
          samplingMode: _samplingMode,
          onDataChanged: _dataChanged,
          battery: widget.battery,
        ),
      ),
    );
  }

  void _openSession(SessionRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionDetailPage(
          data: widget.data,
          sessionId: record.id,
          mapAdapterFactory: widget.mapAdapterFactory,
          onDeleted: _dataChanged,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _revision.removeListener(_onDataRevision);
    _revision.dispose();
    if (widget.samplingMode == null) _samplingMode.dispose();
    if (widget.widgetBridge == null) _widgetBridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab.index,
      children: [
        _RecordPage(
          data: widget.data,
          notifications: widget.notifications,
          locations: widget.locations,
          samplingMode: _samplingMode,
          widgetSync: _widgetSync,
          widgetBridge: _widgetBridge,
          onFocusRecord: _focusRecord,
          refresh: _revision,
          onDataChanged: _dataChanged,
          onOpenSettings: _openSettings,
        ),
        HistoryPage(
          data: widget.data,
          refresh: _revision,
          onChanged: _dataChanged,
          onOpenSettings: _openSettings,
          onOpenSession: _openSession,
        ),
        StatsPage(
          data: widget.data,
          refresh: _revision,
          onOpenSettings: _openSettings,
        ),
      ],
    ),
    bottomNavigationBar: WalkNavBar(
      current: _tab,
      onChanged: (tab) => setState(() => _tab = tab),
    ),
  );
}

/// 启动时发现上次没正常结束的记录，用户的选择。
enum _RecoveryChoice { resume, save, discard }

class _RecordPage extends StatefulWidget {
  const _RecordPage({
    required this.data,
    required this.notifications,
    required this.locations,
    required this.samplingMode,
    required this.widgetSync,
    required this.widgetBridge,
    required this.onFocusRecord,
    required this.refresh,
    required this.onDataChanged,
    required this.onOpenSettings,
  });

  final WalkData data;
  final WalkNotificationPermission notifications;
  final WalkLocationPermission locations;
  final SamplingModeSettings samplingMode;
  final WalkWidgetSync widgetSync;
  final WalkWidgetBridge widgetBridge;

  /// 小组件的按钮把 App 带到前台时，切回记录页
  final VoidCallback onFocusRecord;
  final Listenable refresh;
  final VoidCallback onDataChanged;
  final VoidCallback onOpenSettings;

  @override
  State<_RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<_RecordPage> with WidgetsBindingObserver {
  final GlobalKey<WalkLiveMapState> _mapKey = GlobalKey<WalkLiveMapState>();
  final WalkGpsTracker _gpsTracker = WalkGpsTracker();
  late final RecordingSession _session;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  /// 恢复上次记录时，之前已经记下的时长。秒表只管这次打开之后走的那一段。
  Duration _elapsedBase = Duration.zero;

  Duration get _totalElapsed => _elapsedBase + _stopwatch.elapsed;
  bool _started = false;
  bool _recording = false;
  bool _busy = false;
  bool _isLocating = false;
  LatLng? _deviceLocation;
  double? _deviceAccuracy;
  bool _centerOnNextFix = false;
  String? _gpsError;
  String? _lastStreamError;
  String? _lastMapError;

  /// 有定位权限后显示地图自带的「我的位置」（蓝点 + 朝向）
  bool _showUserLocation = false;

  /// 地图镜头的跟随方式，定位按钮切换
  WalkMapFollowMode _followMode = WalkMapFollowMode.free;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  /// 能做 GPS 实时记录的平台
  bool get _supportsGps => _isAndroid || _isIOS;

  LatLng? get _currentLocation => _gpsTracker.currentLatLng ?? _deviceLocation;

  String get _duration {
    final minutes = _elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get _gpsStatus {
    final accuracy = _gpsTracker.accuracyMeters > 0
        ? _gpsTracker.accuracyMeters
        : _deviceAccuracy;
    if (accuracy != null) return 'GPS ±${accuracy.round()} m';
    if (_gpsError != null) return 'GPS 不可用';
    return _isLocating ? '正在定位' : '点击定位获取位置';
  }

  String? get _accuracyLabel {
    final accuracy = _gpsTracker.accuracyMeters > 0
        ? _gpsTracker.accuracyMeters
        : _deviceAccuracy;
    return accuracy == null ? null : '±${accuracy.round()} m';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshLocationPermission());
    _session = RecordingSession(
      sessions: widget.data.sessions,
      profile: widget.data.profile,
    );
    _gpsTracker.onPosition = _session.onPosition;
    _gpsTracker.addListener(_onGpsChanged);
    widget.samplingMode.addListener(_onSamplingModeChanged);
    // App 已经在运行时，再点小组件按钮：原生通知这里去取指令
    widget.widgetBridge.onActionAvailable = () =>
        unawaited(_consumeWidgetAction());
    // 启动后检查上次是否有没正常结束的记录（App 被系统杀掉等），
    // 处理完再执行小组件带来的指令，免得和恢复提示撞在一起
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_startUp()));
  }

  Future<void> _startUp() async {
    await _checkUnfinished();
    await _consumeWidgetAction();
  }

  /// 把当前记录状态推给桌面小组件。内部会节流，可以放心频繁调用。
  void _pushWidget() {
    final phase = !_started
        ? WalkWidgetPhase.idle
        : (_recording ? WalkWidgetPhase.recording : WalkWidgetPhase.paused);
    widget.widgetSync.updateLive(
      WalkWidgetLive(
        phase: phase,
        distanceM: _gpsTracker.distanceMeters,
        elapsed: _totalElapsed,
        speedKmh: _gpsTracker.speedKmh,
        gpsLabel: _accuracyLabel,
      ),
    );
  }

  /// 取走并执行小组件按钮留下的指令。
  /// 状态对不上就什么都不做（比如小组件还显示「开始」，其实已经在记录）。
  Future<void> _consumeWidgetAction() async {
    final action = await widget.widgetBridge.takePendingAction();
    if (action == null || !mounted) return;
    widget.onFocusRecord();
    switch (action) {
      case WalkWidgetAction.start:
      case WalkWidgetAction.resume:
        if (!_recording) await _startOrResume();
      case WalkWidgetAction.pause:
        if (_recording) await _pause();
      case WalkWidgetAction.stop:
        if (_started) await _finish();
    }
  }

  /// 找出没正常结束的记录，询问继续、保存还是丢弃（设计文档 7.3 异常退出恢复）。
  /// 继续记录只对最新的一条、最后一个点不超过 3 小时的开放；
  /// 距离、时长、轨迹都由已落库的点重新算出（见 [buildResumeState]）。
  Future<void> _checkUnfinished() async {
    try {
      final list = await loadUnfinishedSessions(widget.data.sessions);
      var changed = false;
      for (var i = 0; i < list.length; i++) {
        final u = list[i];
        if (!mounted) return;
        if (u.pointCount == 0) {
          await discardUnfinishedSession(widget.data.sessions, u);
          changed = true;
          continue;
        }
        final start = localTimeIn(u.record.startTime, u.record.timezone);
        // 只有最新的一条、中断不久的才能接着记（见 kMaxResumeAge）
        final canResume = i == 0 && !_started && u.canResume(DateTime.now());
        final _RecoveryChoice? choice;
        if (canResume) {
          choice = await showWalkChoiceDialog<_RecoveryChoice>(
            context,
            icon: Icons.restore,
            title: '上次的步行没有正常结束',
            message:
                '${dateLabel(start)} 开始的记录中断了，可能是 App 被系统关闭。中断前的轨迹已经保存。可以接着记录，也可以先保存或丢弃。',
            summary: [
              WalkSummaryItem('距离', '${fmtKm(u.resume.distanceM)} km'),
              WalkSummaryItem('时长', fmtMmSs(u.resume.totalSeconds)),
              WalkSummaryItem(
                '卡路里（估算）',
                '${u.summary.caloriesKcal.round()} kcal',
              ),
            ],
            choices: const [
              WalkDialogChoice(
                _RecoveryChoice.discard,
                '丢弃',
                destructive: true,
              ),
              WalkDialogChoice(_RecoveryChoice.save, '保存'),
              WalkDialogChoice(_RecoveryChoice.resume, '继续记录', primary: true),
            ],
          );
        } else {
          final save = await showWalkDialog(
            context,
            icon: Icons.restore,
            title: '上次的步行没有正常结束',
            message:
                '${dateLabel(start)} 开始的记录中断了，可能是 App 被系统关闭。中断前的轨迹已经保存，要保存这次记录吗？',
            summary: [
              WalkSummaryItem('距离', '${fmtKm(u.summary.distanceM)} km'),
              WalkSummaryItem('时长', fmtMmSs(u.summary.totalDurationS)),
              WalkSummaryItem(
                '卡路里（估算）',
                '${u.summary.caloriesKcal.round()} kcal',
              ),
            ],
            confirmLabel: '保存记录',
            cancelLabel: '丢弃',
            destructiveCancel: true,
          );
          choice = save == null
              ? null
              : (save ? _RecoveryChoice.save : _RecoveryChoice.discard);
        }
        if (!mounted) return;
        switch (choice) {
          case _RecoveryChoice.resume:
            await _resumeUnfinished(u);
          case _RecoveryChoice.save:
            await saveUnfinishedSession(widget.data.sessions, u);
            changed = true;
          case _RecoveryChoice.discard:
            await discardUnfinishedSession(widget.data.sessions, u);
            changed = true;
          case null:
            // 点到对话框外：留到下次启动再问
            break;
        }
      }
      if (changed) widget.onDataChanged();
    } catch (error) {
      debugPrint('检查未结束记录失败：$error');
    }
  }

  /// 接上被中断的记录，停在「已暂停」，由用户点「继续」再开始定位。
  /// 不自动开始：刚打开 App 时用户可能不在步行路上，不该一声不响地开始定位。
  Future<bool> _resumeUnfinished(UnfinishedSession u) async {
    try {
      // 给最后一个点打上断点、状态改成已暂停：中断期间的空白不会连成线
      await widget.data.sessions.pauseSession(u.record.id);
      await _gpsTracker.clear();
      final state = u.resume;
      _gpsTracker.restore(
        distanceMeters: state.distanceM,
        movingSeconds: state.movingSeconds,
        maxSpeedKmh: state.maxSpeedKmh,
        segments: [
          for (final segment in state.segments)
            [for (final p in segment) LatLng(p.latitude, p.longitude)],
        ],
      );
      await _session.attach(
        record: u.record,
        acceptedPoints: state.acceptedPoints,
      );
      _stopwatch.stop();
      _stopwatch.reset();
      _elapsedBase = Duration(seconds: state.totalSeconds);
      if (!mounted) return false;
      setState(() {
        _started = true;
        _recording = false;
        _elapsed = _elapsedBase;
        _gpsError = null;
      });
      _pushWidget();
      _message('已恢复上次的记录，点「继续」接着记录');
      return true;
    } catch (error) {
      debugPrint('恢复记录失败：$error');
      _message('恢复记录失败：$error');
      return false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _stopwatch.stop();
    widget.widgetBridge.onActionAvailable = null;
    widget.samplingMode.removeListener(_onSamplingModeChanged);
    _gpsTracker.removeListener(_onGpsChanged);
    _gpsTracker.onPosition = null;
    _session.dispose();
    _gpsTracker.dispose();
    super.dispose();
  }

  /// 切到后台时把还在内存里的点写进数据库。
  /// 这样即使之后被系统杀掉，丢的也只是切后台之后的那一小段。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 用户可能刚去系统设置里改了定位权限
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshLocationPermission());
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_session.flush());
    }
  }

  /// 只查不弹窗：已有定位权限就显示「我的位置」。
  Future<void> _refreshLocationPermission() async {
    if (!_supportsGps) return;
    try {
      final granted = (await widget.locations.check()).isGranted;
      if (mounted && granted != _showUserLocation) {
        setState(() {
          _showUserLocation = granted;
          if (!granted) _followMode = WalkMapFollowMode.free;
        });
      }
    } catch (error) {
      debugPrint('查询定位权限失败：$error');
    }
  }

  void _onSamplingModeChanged() {
    if (mounted) setState(() {});
  }

  /// 待开始时点底部左侧按钮：选择采集精度。
  Future<void> _pickSamplingMode() async {
    final error = await chooseSamplingMode(context, widget.samplingMode);
    if (error != null) _message(error);
  }

  void _onGpsChanged() {
    if (!mounted) return;
    final streamError = _gpsTracker.streamError;
    if (streamError != null && streamError.toString() != _lastStreamError) {
      _lastStreamError = streamError.toString();
      _stopwatch.stop();
      _ticker?.cancel();
      _ticker = null;
      setState(() {
        _recording = false;
        _gpsError = _lastStreamError;
      });
      unawaited(
        _session.pause().catchError((Object e) => debugPrint('定位中断后暂停记录失败：$e')),
      );
      _pushWidget();
      _message('GPS 定位中断：$streamError');
      return;
    }

    final location = _gpsTracker.currentLatLng;
    if (_centerOnNextFix && location != null) {
      _centerOnNextFix = false;
      _mapKey.currentState?.recenterTo(location);
    }
    setState(() {});
    _pushWidget();
  }

  /// 开始记录前确认通知权限。返回 true 表示可以开始记录。
  ///
  /// - 已授权：直接开始。
  /// - 未授权：先请求系统授权；仍被拒绝时说明后果，由用户选择「去设置」或「仍然开始」。
  ///   不强制拦截：没有通知时定位仍然可用，只是后台记录更容易被系统停掉，
  ///   而且用户在通知栏看不到记录状态。
  /// - 用户点到对话框外：不开始，下次再点。
  Future<bool> _ensureNotificationPermission() async {
    final permission = widget.notifications;
    try {
      var status = await permission.check();
      if (status == WalkNotificationStatus.denied) {
        status = await permission.request();
      }
      if (status == WalkNotificationStatus.granted) return true;
    } catch (error) {
      // 查询权限失败不应该挡住记录
      debugPrint('检查通知权限失败：$error');
      return true;
    }
    if (!mounted) return false;
    final openSettings = await showWalkDialog(
      context,
      icon: Icons.notifications_off_outlined,
      title: '通知已关闭',
      message:
          '没有通知权限时，切到后台后通知栏不会显示「正在记录」，部分手机也更容易在后台把记录停掉。记录本身仍可以继续。建议到系统设置里允许通知。',
      confirmLabel: '去设置',
      cancelLabel: '仍然开始',
    );
    if (openSettings == true) {
      await permission.openSettings();
      return false;
    }
    return openSettings == false;
  }

  Future<void> _startOrResume() async {
    if (!_supportsGps) {
      _message('GPS 实时记录目前仅支持 Android 和 iPhone');
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (!_started) {
        // 点开始后直接开始，不再弹确认框。
        // 通知权限：没有它，切到后台后通知栏不会显示「正在记录」
        // （已授权时不会有任何提示；系统的授权弹窗是系统弹的，不在这里控制）
        // iOS 后台定位不依赖通知：系统会在状态栏显示蓝色的定位指示，所以只在 Android 上检查
        if (_isAndroid && !await _ensureNotificationPermission()) return;
        if (!mounted) return;
        await _gpsTracker.clear();
        _stopwatch
          ..stop()
          ..reset();
        _elapsedBase = Duration.zero;
        _elapsed = Duration.zero;
      }

      // 每次开始/继续都清掉上次的错误记录，否则同样的错误再次出现时会被当成重复而忽略
      _lastStreamError = null;
      _centerOnNextFix = true;

      final resuming = _started;
      if (!resuming) {
        await _session.start(timezone: deviceTimezoneName());
      }
      try {
        await _gpsTracker.start(mode: widget.samplingMode.mode);
      } catch (_) {
        // 定位没起来（没权限、定位服务关闭）：不留下一条空记录
        if (!resuming) await _session.discard();
        rethrow;
      }
      if (resuming) await _session.resume();
      if (!mounted) return;
      _stopwatch.start();
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && _recording) {
          setState(() => _elapsed = _totalElapsed);
          // 站着不动时定位不会回调，靠这里定期给小组件一个心跳
          _pushWidget();
        }
      });
      setState(() {
        _started = true;
        _recording = true;
        _gpsError = null;
        _showUserLocation = true;
        if (_followMode == WalkMapFollowMode.free) {
          _followMode = WalkMapFollowMode.follow;
        }
      });
      _pushWidget();
      final location = _currentLocation;
      if (location != null) _mapKey.currentState?.recenterTo(location);
    } on WalkGpsException catch (error) {
      if (mounted) setState(() => _gpsError = error.message);
      _message(error.message);
    } catch (error) {
      _message('无法启动 GPS 记录：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pause() async {
    if (_busy || !_recording) return;
    setState(() => _busy = true);
    _stopwatch.stop();
    _ticker?.cancel();
    _ticker = null;
    try {
      await _gpsTracker.pause();
      await _session.pause();
      if (!mounted) return;
      setState(() {
        _recording = false;
        _elapsed = _totalElapsed;
      });
      _pushWidget();
    } catch (error) {
      _message('暂停 GPS 记录失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    if (_busy || !_started) return;
    if (_recording) await _pause();
    if (!mounted) return;

    final distanceM = _gpsTracker.distanceMeters;
    final totalSeconds = _totalElapsed.inSeconds;
    final moving = _gpsTracker.movingDurationSeconds;
    final movingSeconds = moving > totalSeconds ? totalSeconds : moving;
    final kcal = _session.estimateKcal(
      distanceM: distanceM,
      movingSeconds: movingSeconds,
    );

    final confirmed = await showWalkDialog(
      context,
      icon: Icons.flag_outlined,
      title: '结束这次步行？',
      message: _session.usedDefaultWeight
          ? '结束后保存到历史记录。尚未设置体重，卡路里按 ${kDefaultWeightKg.round()} kg 估算，可在「设置」里填写。'
          : '结束后保存到历史记录，可以在历史页查看。',
      summary: [
        WalkSummaryItem('距离', '${fmtKm(distanceM)} km'),
        WalkSummaryItem('时长', _duration),
        WalkSummaryItem('卡路里（估算）', '${kcal.round()} kcal'),
      ],
      confirmLabel: '结束并保存',
      cancelLabel: '继续',
    );
    if (!mounted || confirmed != true) return;

    // 过短（< 50 m 或 < 1 分钟）：问用户保存还是丢弃；点到对话框外则不结束
    var discard = false;
    if (isTooShortSession(distanceM: distanceM, totalSeconds: totalSeconds)) {
      final save = await showTooShortDialog(
        context,
        meters: '${distanceM.round()} m',
        duration: _duration,
      );
      if (!mounted || save == null) return;
      discard = !save;
    }

    try {
      if (discard) {
        await _session.discard();
      } else {
        await _session.finish(
          distanceM: distanceM,
          movingSeconds: movingSeconds,
          totalSeconds: totalSeconds,
          maxSpeedKmh: _gpsTracker.maxSpeedKmh,
        );
      }
    } catch (error) {
      // 保存失败：保持当前状态，用户可以再点一次结束
      _message('保存失败：$error');
      return;
    }

    await _gpsTracker.clear();
    _stopwatch
      ..stop()
      ..reset();
    _elapsedBase = Duration.zero;
    if (!mounted) return;
    setState(() {
      _started = false;
      _recording = false;
      _elapsed = Duration.zero;
      _gpsError = null;
    });
    _pushWidget();
    widget.onDataChanged();
    _message(discard ? '已丢弃这次记录' : '已保存到历史记录');
  }

  Future<void> _locateCurrentPosition({required bool showErrors}) async {
    if (!_supportsGps) {
      if (showErrors) _message('GPS 定位目前仅支持 Android 和 iPhone');
      return;
    }
    if (_isLocating) return;
    setState(() => _isLocating = true);
    try {
      final position = await _gpsTracker.locateCurrentPosition();
      if (!mounted) return;
      final location = LatLng(position.latitude, position.longitude);
      final followable = _showUserLocation;
      setState(() {
        _deviceLocation = location;
        _deviceAccuracy = position.accuracy;
        _gpsError = null;
        // 能定位到，说明已经有权限了
        _showUserLocation = true;
        _followMode = WalkMapFollowMode.follow;
      });
      // 刚拿到权限时「我的位置」还没出来，先手动把镜头移过去
      if (!followable) _mapKey.currentState?.recenterTo(location);
    } on WalkGpsException catch (error) {
      if (mounted) setState(() => _gpsError = error.message);
      if (showErrors && mounted) _message(error.message);
    } catch (error) {
      if (mounted) setState(() => _gpsError = error.toString());
      if (showErrors && mounted) _message('无法获取当前位置：$error');
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// 定位按钮。有「我的位置」时按谷歌地图的方式切换跟随：
  /// 自由 → 跟随 → 跟随朝向 → 跟随……
  void _onLocateButton() {
    if (_showUserLocation) {
      setState(() => _followMode = _followMode.next);
      return;
    }
    _recenterMap();
  }

  void _onFollowModeChanged(WalkMapFollowMode mode) {
    if (mounted && mode != _followMode) setState(() => _followMode = mode);
  }

  void _recenterMap() {
    final location = _currentLocation;
    if (location != null) {
      _mapKey.currentState?.recenterTo(location);
      return;
    }
    unawaited(_locateCurrentPosition(showErrors: true));
  }

  void _onMapError(Object error) {
    final message = error.toString();
    if (_lastMapError == message) return;
    _lastMapError = message;
    if (mounted) _message('地图更新失败：$error');
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showWalkSnack(message, icon: Icons.info_outline);
  }

  String? _pace(double speedKmh) {
    if (speedKmh <= 0) return null;
    final secondsPerKm = (3600 / speedKmh).round();
    return "${secondsPerKm ~/ 60}'${(secondsPerKm % 60).toString().padLeft(2, '0')}\"";
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fabKind = !_started
        ? WalkFabKind.start
        : _recording
        ? WalkFabKind.pause
        : WalkFabKind.resume;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: WalkLiveMap(
              key: _mapKey,
              segments: _gpsTracker.routeSegments,
              currentLocation: _currentLocation,
              revision: _gpsTracker.revision,
              onError: _onMapError,
              showUserLocation: _showUserLocation,
              followMode: _followMode,
              onFollowModeChanged: _onFollowModeChanged,
            ),
          ),
          Positioned(
            top: 0,
            left: 16,
            right: 16,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_started)
                      WalkRecordOverlay(
                        recording: _recording,
                        gait: _recording ? WalkGait.walk : WalkGait.idle,
                        distance: (_gpsTracker.distanceMeters / 1000)
                            .toStringAsFixed(2),
                        duration: _duration,
                        speed: _gpsTracker.speedKmh > 0
                            ? _gpsTracker.speedKmh.toStringAsFixed(1)
                            : null,
                        pace: _pace(_gpsTracker.speedKmh),
                        gpsAccuracy: _accuracyLabel ?? 'GPS 定位中',
                      )
                    else
                      _TodaySummary(
                        data: widget.data,
                        refresh: widget.refresh,
                        onSettings: widget.onOpenSettings,
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const WalkMapChip(
                          icon: Icons.cloud_outlined,
                          label: '天气未接入',
                        ),
                        WalkMapChip(
                          icon: Icons.gps_fixed,
                          label: _gpsStatus,
                          iconColor: _gpsError == null ? null : cs.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 220,
            child: Column(
              children: [
                _MapActionButton(
                  icon: Icons.layers_outlined,
                  label: '图层',
                  onPressed: () => _message('当前使用 OpenFreeMap Liberty 地图样式'),
                ),
                const SizedBox(height: 10),
                _MapActionButton(
                  icon: _showUserLocation
                      ? _followMode.icon
                      : Icons.my_location,
                  label: _showUserLocation ? _followMode.tooltip : '定位',
                  emphasized: true,
                  isBusy: _isLocating,
                  onPressed: _onLocateButton,
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: WalkControlPanel(
              fabKind: fabKind,
              onFab: _recording
                  ? () => unawaited(_pause())
                  : () => unawaited(_startOrResume()),
              onStop: _started ? () => unawaited(_finish()) : null,
              onLock: () => _message('锁定按钮功能尚未接入'),
              modeLabel: widget.samplingMode.mode.panelLabel,
              modeIcon: samplingModeIcon(widget.samplingMode.mode),
              onMode: () => unawaited(_pickSamplingMode()),
              onNoise: () => _message('噪音采集尚未接入'),
              footer: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 16,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _started
                          ? 'GPS 实时记录 · 轨迹每 5 秒保存到本机'
                          : '${_isIOS ? 'iPhone' : 'Android'} GPS · 地图数据通过网络加载',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodaySummary extends StatefulWidget {
  const _TodaySummary({
    required this.data,
    required this.refresh,
    required this.onSettings,
  });

  final WalkData data;
  final Listenable refresh;
  final VoidCallback onSettings;

  @override
  State<_TodaySummary> createState() => _TodaySummaryState();
}

class _TodaySummaryState extends State<_TodaySummary> {
  StatSummary? _today;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final summary = await widget.data.stats.summaryForDay(DateTime.now());
      if (mounted) setState(() => _today = summary);
    } catch (error) {
      debugPrint('今日汇总加载失败：$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final today = _today;
    final km = fmtKm(today?.distanceM ?? 0);
    final detail = today == null || today.sessionCount == 0
        ? '今天还没有记录'
        : '${today.sessionCount} 次 · ${today.caloriesKcal.round()} kcal（估算）';

    return Material(
      color: cs.surfaceContainerLowest,
      elevation: WalkElevation.level1,
      borderRadius: BorderRadius.circular(WalkRadius.lg),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(Icons.directions_walk, color: cs.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('今天已走 $km km', style: text.titleSmall),
                  Text(
                    detail,
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: widget.onSettings,
              icon: const Icon(Icons.settings_outlined),
              tooltip: '设置',
            ),
          ],
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.emphasized = false,
    this.isBusy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool emphasized;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: emphasized ? cs.primary : cs.surfaceContainerLowest,
      elevation: WalkElevation.level1,
      borderRadius: BorderRadius.circular(WalkRadius.md),
      child: IconButton(
        onPressed: isBusy ? null : onPressed,
        tooltip: label,
        color: emphasized ? cs.onPrimary : cs.onSurfaceVariant,
        icon: isBusy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
      ),
    );
  }
}
