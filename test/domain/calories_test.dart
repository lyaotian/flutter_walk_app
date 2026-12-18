import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/domain/calories.dart';

void main() {
  group('metForWalkingKmh', () {
    test('各速度段的 MET', () {
      expect(metForWalkingKmh(2.0), 2.5);
      expect(metForWalkingKmh(3.5), 2.8);
      expect(metForWalkingKmh(4.5), 3.0);
      expect(metForWalkingKmh(5.2), 3.5);
      expect(metForWalkingKmh(6.0), 4.3);
      expect(metForWalkingKmh(6.8), 5.0);
      expect(metForWalkingKmh(8.0), 7.0);
    });

    test('分段边界落在较高一档', () {
      expect(metForWalkingKmh(3.2), 2.8);
      expect(metForWalkingKmh(4.8), 3.5);
    });

    test('MET 随速度单调不减', () {
      var last = 0.0;
      for (var v = 0.5; v <= 9; v += 0.1) {
        final met = metForWalkingKmh(v);
        expect(met, greaterThanOrEqualTo(last), reason: '速度 $v');
        last = met;
      }
    });
  });

  group('estimateWalkingKcal', () {
    test('公式：MET × 体重 × 小时', () {
      // 5.24 km/h → MET 3.5；68 kg；3310 秒
      expect(
        estimateWalkingKcal(
          avgSpeedKmh: 5.24,
          movingSeconds: 3310,
          weightKg: 68,
        ),
        closeTo(3.5 * 68 * 3310 / 3600, 0.001),
      );
    });

    test('时长、体重、速度为 0 或非法时返回 0', () {
      expect(
        estimateWalkingKcal(avgSpeedKmh: 5, movingSeconds: 0, weightKg: 68),
        0,
      );
      expect(
        estimateWalkingKcal(avgSpeedKmh: 5, movingSeconds: 600, weightKg: 0),
        0,
      );
      expect(
        estimateWalkingKcal(avgSpeedKmh: 0, movingSeconds: 600, weightKg: 68),
        0,
      );
      expect(
        estimateWalkingKcal(
          avgSpeedKmh: double.nan,
          movingSeconds: 600,
          weightKg: 68,
        ),
        0,
      );
    });

    test('体重越大、时间越长，消耗越多', () {
      final a = estimateWalkingKcal(
        avgSpeedKmh: 5,
        movingSeconds: 600,
        weightKg: 60,
      );
      final b = estimateWalkingKcal(
        avgSpeedKmh: 5,
        movingSeconds: 600,
        weightKg: 80,
      );
      final c = estimateWalkingKcal(
        avgSpeedKmh: 5,
        movingSeconds: 1200,
        weightKg: 60,
      );
      expect(b, greaterThan(a));
      expect(c, closeTo(a * 2, 0.001));
    });
  });
}
