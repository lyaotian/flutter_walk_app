import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/replay_track.dart';
import 'package:flutter_walk_app/ui/replay/track_data.dart';

import '../data/test_support.dart';

/// 沿纬度方向每秒前进 1.4 米的纬度增量
const double _step = 1.4 / 111195;

TrackPointData pt(
  DateTime t,
  double lat, {
  double lng = 139.704,
  double? altitude,
  double? speed,
  bool segmentBreak = false,
  bool filtered = false,
}) => TrackPointData(
  timestamp: t,
  latitude: lat,
  longitude: lng,
  altitudeM: altitude,
  speedMps: speed,
  segmentBreak: segmentBreak,
  isFiltered: filtered,
);

/// 每秒一个点，匀速直行。
List<TrackPointData> line(
  int count, {
  double? speed,
  double? Function(int i)? altitude,
}) {
  final t0 = tokyoTime(2026, 12, 15, 18);
  return [
    for (var i = 0; i < count; i++)
      pt(
        t0.add(Duration(seconds: i)),
        35.670 + i * _step,
        speed: speed,
        altitude: altitude?.call(i),
      ),
  ];
}

void main() {
  group('movingAverage', () {
    test('窗口为 1 原样返回', () {
      expect(movingAverage([1, 2, 3], 1), [1, 2, 3]);
    });

    test('居中平均，两端只用存在的点', () {
      final r = movingAverage([0, 10, 20, 30, 40], 3);
      expect(r[0], 5); // (0+10)/2
      expect(r[1], 10); // (0+10+20)/3
      expect(r[4], 35); // (30+40)/2
    });

    test('空值不参与平均，本来是空的位置仍然是空', () {
      final r = movingAverage([10, null, 30], 3);
      expect(r[0], 10);
      expect(r[1], isNull);
      expect(r[2], 30);
    });

    test('空列表', () {
      expect(movingAverage([], 5), isEmpty);
    });
  });

  group('buildReplayTrack', () {
    test('没有点：空轨迹', () {
      expect(buildReplayTrack(const []).isEmpty, isTrue);
    });

    test('匀速直行：距离和时长', () {
      final track = buildReplayTrack(line(61));

      expect(track.length, 61);
      expect(track.points.first.distanceKm, 0);
      expect(track.points.first.elapsed, Duration.zero);
      expect(track.totalKm, closeTo(60 * 1.4 / 1000, 0.0005));
      expect(track.totalElapsed, const Duration(seconds: 60));
    });

    test('距离和时长逐点不减', () {
      final track = buildReplayTrack(line(100));

      for (var i = 1; i < track.length; i++) {
        expect(
          track.points[i].distanceKm,
          greaterThanOrEqualTo(track.points[i - 1].distanceKm),
        );
        expect(
          track.points[i].elapsed,
          greaterThanOrEqualTo(track.points[i - 1].elapsed),
        );
      }
    });

    test('被标记为已过滤的点不参与', () {
      final pts = line(30);
      final marked = [
        for (var i = 0; i < pts.length; i++)
          i % 3 == 1
              ? pt(pts[i].timestamp, pts[i].latitude, filtered: true)
              : pts[i],
      ];

      expect(buildReplayTrack(marked).length, 20);
    });

    test('非法坐标被丢弃', () {
      final t0 = tokyoTime(2026, 12, 15, 18);
      final pts = [
        pt(t0, 35.670),
        pt(t0.add(const Duration(seconds: 1)), double.nan),
        pt(t0.add(const Duration(seconds: 2)), 95),
        pt(
          t0.add(const Duration(seconds: 3)),
          35.670 + 3 * _step,
          lng: double.nan,
        ),
        pt(t0.add(const Duration(seconds: 4)), 35.670 + 4 * _step),
      ];

      expect(buildReplayTrack(pts).length, 2);
    });

    test('速度超过 25 km/h 的跳点视为漂移，并且之后仍以上一个有效点为准', () {
      final t0 = tokyoTime(2026, 12, 15, 18);
      final pts = [
        pt(t0, 35.670),
        pt(t0.add(const Duration(seconds: 1)), 35.670 + _step),
        // 1 秒跳了约 200 米
        pt(t0.add(const Duration(seconds: 2)), 35.670 + 200 / 111195),
        pt(t0.add(const Duration(seconds: 3)), 35.670 + 3 * _step),
      ];

      final track = buildReplayTrack(pts);

      expect(track.length, 3);
      expect(track.totalKm, closeTo(3 * 1.4 / 1000, 0.0005));
    });

    test('时间戳相同或倒退的点被丢弃', () {
      final t0 = tokyoTime(2026, 12, 15, 18);
      final pts = [
        pt(t0, 35.670),
        pt(t0, 35.671),
        pt(t0.subtract(const Duration(seconds: 5)), 35.672),
        pt(t0.add(const Duration(seconds: 1)), 35.670 + _step),
      ];

      expect(buildReplayTrack(pts).length, 2);
    });

    test('暂停期间不计入时长和距离，断点处标记为暂停', () {
      final t0 = tokyoTime(2026, 12, 15, 18);
      final first = [
        for (var i = 0; i < 30; i++)
          pt(
            t0.add(Duration(seconds: i)),
            35.670 + i * _step,
            segmentBreak: i == 29,
          ),
      ];
      // 暂停 10 分钟，恢复时人在 1 公里外
      final t1 = t0.add(const Duration(minutes: 10));
      final second = [
        for (var i = 0; i < 30; i++)
          pt(t1.add(Duration(seconds: i)), 35.680 + i * _step),
      ];

      final track = buildReplayTrack([...first, ...second]);

      expect(track.length, 60);
      expect(track.points[29].paused, isTrue);
      expect(track.points[28].paused, isFalse);
      expect(track.totalElapsed, const Duration(seconds: 58));
      expect(track.totalKm, closeTo(58 * 1.4 / 1000, 0.001));
      // 断点前后两个点：时长和距离一样，进度条上没有「暂停的那 10 分钟」
      expect(track.points[30].elapsed, track.points[29].elapsed);
      expect(track.points[30].distanceKm, track.points[29].distanceKm);
    });
  });

  group('速度', () {
    test('优先用定位自带的速度（m/s → km/h）', () {
      final track = buildReplayTrack(line(30, speed: 1.4));

      for (final p in track.points) {
        expect(p.speedKmh, closeTo(5.04, 0.01));
      }
    });

    test('没有定位速度时，用相邻点的距离除以时间；第一个点借用后面的', () {
      final track = buildReplayTrack(line(30));

      for (final p in track.points) {
        expect(p.speedKmh, isNotNull);
        expect(p.speedKmh, closeTo(1.4 * 3.6, 0.05));
      }
    });

    test('做了滑动平均：一个突然的毛刺被压低', () {
      final t0 = tokyoTime(2026, 12, 15, 18);
      final pts = [
        for (var i = 0; i < 30; i++)
          pt(
            t0.add(Duration(seconds: i)),
            35.670 + i * _step,
            speed: i == 15 ? 6.0 : 1.4,
          ),
      ];

      final track = buildReplayTrack(pts);

      // 原始 21.6 km/h；窗口 5：(4 × 5.04 + 21.6) / 5 = 8.35
      expect(track.points[15].speedKmh, closeTo(8.35, 0.05));
    });
  });

  group('海拔', () {
    test('做了滑动平均，海拔毛刺被压低', () {
      final track = buildReplayTrack(
        line(30, altitude: (i) => i == 15 ? 100 : 30),
      );

      // (4 × 30 + 100) / 5 = 44
      expect(track.points[15].altitudeM, closeTo(44, 0.01));
      expect(track.points[14].altitudeM, greaterThan(30));
      expect(track.points[2].altitudeM, 30);
    });

    test('没有海拔数据：曲线没有这个指标', () {
      final track = buildReplayTrack(line(30));

      expect(track.hasMetric(WalkMetricKind.elevation), isFalse);
      expect(track.rangeOf(WalkMetricKind.elevation), isNull);
    });

    test('噪音和步频目前没有采集', () {
      final track = buildReplayTrack(line(30, altitude: (i) => 30));

      expect(track.hasMetric(WalkMetricKind.noise), isFalse);
      expect(track.hasMetric(WalkMetricKind.cadence), isFalse);
      expect(track.hasMetric(WalkMetricKind.speed), isTrue);
    });
  });

  group('抽稀', () {
    test('超过上限就抽稀，首尾保留', () {
      final track = buildReplayTrack(line(5000), maxPoints: 1500);

      expect(track.length, lessThanOrEqualTo(1500));
      expect(track.points.first.elapsed, Duration.zero);
      expect(track.totalElapsed, const Duration(seconds: 4999));
      expect(track.totalKm, closeTo(4999 * 1.4 / 1000, 0.01));
    });

    test('抽稀不会把暂停断点吃掉', () {
      final t0 = tokyoTime(2026, 12, 15, 18);
      final pts = [
        for (var i = 0; i < 5000; i++)
          pt(
            t0.add(Duration(seconds: i)),
            35.670 + i * _step,
            segmentBreak: i == 2501,
          ),
      ];

      final track = buildReplayTrack(pts, maxPoints: 1500);

      expect(track.points.where((p) => p.paused), isNotEmpty);
    });

    test('点数不超过上限时不动', () {
      expect(buildReplayTrack(line(100), maxPoints: 1500).length, 100);
    });
  });

  group('replayCurveTitles', () {
    test('速度和海拔标题写结论', () {
      final track = buildReplayTrack(
        line(60, speed: 1.4, altitude: (i) => 30 + i * 0.5),
      );

      final titles = replayCurveTitles(track);

      expect(titles[WalkMetricKind.speed], contains('最高'));
      expect(titles[WalkMetricKind.speed], contains('平均'));
      expect(titles[WalkMetricKind.elevation], contains('海拔'));
      expect(titles[WalkMetricKind.elevation], contains('相差'));
      expect(titles.containsKey(WalkMetricKind.noise), isFalse);
    });

    test('没有海拔时不给海拔标题', () {
      final titles = replayCurveTitles(buildReplayTrack(line(60)));

      expect(titles.containsKey(WalkMetricKind.elevation), isFalse);
    });

    test('空轨迹没有标题', () {
      expect(replayCurveTitles(const WalkTrack([])), isEmpty);
    });
  });
}
