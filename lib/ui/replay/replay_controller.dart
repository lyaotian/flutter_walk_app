import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'track_data.dart';

/// 回放控制器：曲线、地图、播放条共享的唯一状态。
///
/// 谁都不直接改别人，只读写这里：
/// - 曲线上拖动 → [seekToIndex]
/// - 滑块拖动   → [seekToFraction]
/// - 播放按钮   → [play] / [pause]
/// - 地图适配层 → 监听本对象，把 [current] 画成高亮点
///
/// 使用 [Ticker] 驱动播放，随屏幕刷新而非定时器；组件销毁时必须 [dispose]。
class WalkReplayController extends ChangeNotifier {
  WalkReplayController({
    required this.track,
    TickerProvider? vsync,
    double speedMultiplier = 30,
  }) : _speed = speedMultiplier {
    if (vsync != null) _ticker = vsync.createTicker(_onTick);
  }

  WalkTrack track;
  Ticker? _ticker;
  Duration _lastTick = Duration.zero;
  double _speed;

  int _index = 0;
  bool _playing = false;

  /// 播放时的「游标」，用 double 保存以获得平滑的亚点位置
  double _cursorMs = 0;

  /// 用户是否正在拖动曲线 / 滑块（拖动时暂停自动播放，松手后恢复）
  bool _scrubbing = false;
  bool _resumeAfterScrub = false;

  int get index => _index;
  bool get playing => _playing;
  bool get scrubbing => _scrubbing;
  double get speedMultiplier => _speed;

  WalkTrackPoint? get current => track.isEmpty ? null : track.points[_index];

  /// 0~1
  double get fraction {
    final total = track.totalElapsed.inMilliseconds;
    if (total <= 0) return 0;
    return (current!.elapsed.inMilliseconds / total).clamp(0.0, 1.0);
  }

  bool get atEnd => !track.isEmpty && _index >= track.length - 1;

  /// 播放倍速：真实时间 × 倍数。默认 30 倍，一小时的步行约 2 分钟放完。
  set speedMultiplier(double v) {
    _speed = v.clamp(1, 600);
    notifyListeners();
  }

  void replaceTrack(WalkTrack t) {
    pause();
    track = t;
    _index = 0;
    _cursorMs = 0;
    notifyListeners();
  }

  // ---- 定位 ----

  void seekToIndex(int i) {
    if (track.isEmpty) return;
    final n = i.clamp(0, track.length - 1);
    if (n == _index) return;
    _index = n;
    _cursorMs = track.points[n].elapsed.inMilliseconds.toDouble();
    notifyListeners();
  }

  void seekToFraction(double f) {
    if (track.isEmpty) return;
    final ms = track.totalElapsed.inMilliseconds * f.clamp(0.0, 1.0);
    _cursorMs = ms;
    final n = track.indexAtTime(Duration(milliseconds: ms.round()));
    if (n != _index) {
      _index = n;
      notifyListeners();
    }
  }

  void seekToDistance(double km) => seekToIndex(track.indexAtDistance(km));

  // ---- 拖动 ----

  void beginScrub() {
    _scrubbing = true;
    _resumeAfterScrub = _playing;
    if (_playing) pause();
  }

  void endScrub() {
    _scrubbing = false;
    if (_resumeAfterScrub && !atEnd) play();
    _resumeAfterScrub = false;
  }

  // ---- 播放 ----

  void play() {
    if (track.isEmpty || _ticker == null) return;
    if (atEnd) {
      _index = 0;
      _cursorMs = 0;
    }
    if (_playing) return;
    _playing = true;
    _lastTick = Duration.zero;
    _ticker!.start();
    notifyListeners();
  }

  void pause() {
    if (!_playing) return;
    _playing = false;
    _ticker?.stop();
    notifyListeners();
  }

  void toggle() => _playing ? pause() : play();

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    _cursorMs += dt.inMilliseconds * _speed;
    final total = track.totalElapsed.inMilliseconds.toDouble();
    if (_cursorMs >= total) {
      _cursorMs = total;
      _index = track.length - 1;
      pause();
      return;
    }
    final n = track.indexAtTime(Duration(milliseconds: _cursorMs.round()));
    if (n != _index) {
      _index = n;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}
