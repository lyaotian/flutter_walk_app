import 'dart:ui' show Size;

import 'package:flutter/painting.dart' show EdgeInsets;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/ui/replay/map_geometry.dart';
import 'package:flutter_walk_app/ui/replay/track_data.dart';

WalkTrackPoint p(double lat, double lng, {bool paused = false}) =>
    WalkTrackPoint(
      lat: lat,
      lng: lng,
      elapsed: Duration.zero,
      distanceKm: 0,
      paused: paused,
    );

WalkTrack track(List<WalkTrackPoint> pts) => WalkTrack(pts);

void main() {
  group('splitTrackSegments', () {
    test('没有暂停：一整段', () {
      final segs = splitTrackSegments(
        track([p(35, 139), p(35.001, 139), p(35.002, 139)]),
      );

      expect(segs, hasLength(1));
      expect(segs.single, hasLength(3));
    });

    test('在暂停断点处切开', () {
      final segs = splitTrackSegments(
        track([
          p(35, 139),
          p(35.001, 139),
          p(35.002, 139, paused: true),
          p(35.01, 139),
          p(35.011, 139),
          p(35.012, 139),
        ]),
      );

      expect(segs.map((s) => s.length), [3, 3]);
    });

    test('只有一个点的段画不出线，被丢掉', () {
      final segs = splitTrackSegments(
        track([
          p(35, 139),
          p(35.001, 139, paused: true),
          p(35.01, 139, paused: true), // 这一段只有一个点
          p(35.02, 139),
          p(35.021, 139),
        ]),
      );

      expect(segs.map((s) => s.length), [2, 2]);
    });

    test('空轨迹', () {
      expect(splitTrackSegments(const WalkTrack([])), isEmpty);
    });
  });

  group('buildTrackRuns', () {
    final five = track([
      for (var i = 0; i < 5; i++) p(35 + i * 0.001, 139),
    ]);

    test('不着色：一整条', () {
      final runs = buildTrackRuns(five);

      expect(runs, hasLength(1));
      expect(runs.single.points, hasLength(5));
      expect(runs.single.level, 0);
    });

    test('颜色变化处切开，相邻两条共用接合点', () {
      final runs = buildTrackRuns(
        five,
        fractions: const [0, 0, 1, 1, 1],
        levels: 12,
      );

      expect(runs, hasLength(2));
      expect(runs[0].level, 0);
      expect(runs[0].points, hasLength(2));
      expect(runs[1].level, 11);
      expect(runs[1].points, hasLength(4));
      expect(
        runs[1].points.first.lat,
        runs[0].points.last.lat,
        reason: '两条线首尾相接，中间没有缝',
      );
    });

    test('暂停断点处不连线', () {
      final t = track([
        p(35.000, 139),
        p(35.001, 139),
        p(35.002, 139, paused: true),
        p(35.010, 139),
        p(35.011, 139),
      ]);

      final runs = buildTrackRuns(t);

      expect(runs, hasLength(2));
      expect(runs[0].points, hasLength(3));
      expect(runs[1].points, hasLength(2));
      expect(runs[1].points.first.lat, 35.010);
    });

    test('比例数量和点数对不上：当作不着色', () {
      final runs = buildTrackRuns(five, fractions: const [0, 1]);

      expect(runs, hasLength(1));
    });

    test('比例是 NaN 或超出 0~1：取中间值或夹到边界', () {
      final nan = buildTrackRuns(
        track([p(35, 139), p(35.001, 139)]),
        fractions: const [0, double.nan],
        levels: 12,
      );
      expect(nan.single.level, 6);

      final over = buildTrackRuns(
        track([p(35, 139), p(35.001, 139)]),
        fractions: const [0, 5],
        levels: 12,
      );
      expect(over.single.level, 11);
    });

    test('只有一个点：没有线', () {
      expect(buildTrackRuns(track([p(35, 139)])), isEmpty);
    });
  });

  group('fitCamera', () {
    const viewport = Size(360, 360);
    const noPadding = EdgeInsets.zero;

    test('空轨迹返回 null', () {
      expect(
        fitCamera(const WalkTrack([]), viewport: viewport),
        isNull,
      );
    });

    test('只有一个点：以它为中心，用固定缩放', () {
      final fit = fitCamera(track([p(35.66, 139.7)]), viewport: viewport)!;

      expect(fit.lat, closeTo(35.66, 1e-9));
      expect(fit.lng, closeTo(139.7, 1e-9));
      expect(fit.zoom, 16);
    });

    test('所有点重合，同样用固定缩放', () {
      final fit = fitCamera(
        track([p(35.66, 139.7), p(35.66, 139.7)]),
        viewport: viewport,
      )!;

      expect(fit.zoom, 16);
    });

    test('范围大一倍，缩放小 1 级', () {
      final small = fitCamera(
        track([p(35, 139), p(35, 139.01)]),
        viewport: viewport,
        padding: noPadding,
      )!;
      final big = fitCamera(
        track([p(35, 139), p(35, 139.02)]),
        viewport: viewport,
        padding: noPadding,
      )!;

      expect(small.zoom - big.zoom, closeTo(1, 1e-6));
    });

    test('经度跨 360 度、地图一屏 512 像素：缩放为 0（世界地图）', () {
      final fit = fitCamera(
        track([p(0, -180), p(0, 180)]),
        viewport: const Size(512, 512),
        padding: noPadding,
        minZoom: 0,
      )!;

      expect(fit.zoom, 0);
    });

    test('中心在范围正中', () {
      final fit = fitCamera(
        track([p(35.00, 139.00), p(35.01, 139.02)]),
        viewport: viewport,
        padding: noPadding,
      )!;

      expect(fit.lng, closeTo(139.01, 1e-9));
      expect(fit.lat, closeTo(35.005, 1e-4));
    });

    test('留白越大，缩放越小', () {
      final t = track([p(35, 139), p(35, 139.01)]);
      final tight = fitCamera(t, viewport: viewport, padding: noPadding)!;
      final padded = fitCamera(
        t,
        viewport: viewport,
        padding: const EdgeInsets.all(60),
      )!;

      expect(padded.zoom, lessThan(tight.zoom));
    });

    test('留白比地图还大：退回不留白，不会算出负数', () {
      final fit = fitCamera(
        track([p(35, 139), p(35, 139.01)]),
        viewport: const Size(100, 100),
        padding: const EdgeInsets.all(80),
      )!;

      expect(fit.zoom.isFinite, isTrue);
      expect(fit.zoom, greaterThan(0));
    });

    test('范围极小时缩放不超过上限', () {
      final fit = fitCamera(
        track([p(35, 139), p(35, 139.0000005)]),
        viewport: viewport,
        padding: noPadding,
      )!;

      expect(fit.zoom, 18);
    });

    test('纬度方向更长时，由纬度决定缩放', () {
      final tall = fitCamera(
        track([p(35.0, 139), p(35.02, 139.001)]),
        viewport: viewport,
        padding: noPadding,
      )!;
      final wide = fitCamera(
        track([p(35.0, 139), p(35.001, 139.02)]),
        viewport: viewport,
        padding: noPadding,
      )!;

      expect(tall.zoom, closeTo(wide.zoom, 0.6));
    });
  });
}
