import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/sampling_mode.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  group('定位参数', () {
    test('标准模式与接入采集精度之前的设置完全一致', () {
      final c = samplingConfigFor(WalkSamplingMode.standard);

      expect(c.accuracy, LocationAccuracy.high);
      expect(c.interval, const Duration(seconds: 1));
      expect(c.distanceFilter, 1);
    });

    test('省电：5 秒一次，距离过滤 3 米，仍用 GPS 级精度', () {
      final c = samplingConfigFor(WalkSamplingMode.saver);

      expect(c.interval, const Duration(seconds: 5));
      expect(c.distanceFilter, 3);
      expect(
        c.accuracy,
        LocationAccuracy.high,
        reason: '降到 medium 以下会改用基站定位，精度超过 30 米，点会被全部过滤',
      );
    });

    test('高精度：1 秒一次，最高精度，不做距离过滤', () {
      final c = samplingConfigFor(WalkSamplingMode.precise);

      expect(c.interval, const Duration(seconds: 1));
      expect(c.accuracy, LocationAccuracy.best);
      expect(c.distanceFilter, 0);
    });

    test('省电的间隔最长，其余不比标准更慢', () {
      final saver = samplingConfigFor(WalkSamplingMode.saver).interval;
      final standard = samplingConfigFor(WalkSamplingMode.standard).interval;
      final precise = samplingConfigFor(WalkSamplingMode.precise).interval;

      expect(saver, greaterThan(standard));
      expect(precise, lessThanOrEqualTo(standard));
    });
  });

  group('locationSettingsFor', () {
    test('Android：带前台服务通知，参数与模式一致', () {
      for (final mode in WalkSamplingMode.values) {
        final s = locationSettingsFor(mode, android: true);
        final c = samplingConfigFor(mode);

        expect(s, isA<AndroidSettings>());
        s as AndroidSettings;
        expect(s.accuracy, c.accuracy);
        expect(s.distanceFilter, c.distanceFilter);
        expect(s.intervalDuration, c.interval);
        expect(s.foregroundNotificationConfig, isNotNull);
        expect(s.foregroundNotificationConfig!.notificationTitle, '步行记录正在记录');
      }
    });

    test('iOS：允许后台定位、不自动暂停、显示蓝色指示、按运动类定位', () {
      for (final mode in WalkSamplingMode.values) {
        final s = locationSettingsFor(mode, android: false, ios: true);
        final c = samplingConfigFor(mode);

        expect(s, isA<AppleSettings>());
        s as AppleSettings;
        expect(s.accuracy, c.accuracy);
        expect(s.distanceFilter, c.distanceFilter);
        expect(s.allowBackgroundLocationUpdates, isTrue);
        expect(
          s.pauseLocationUpdatesAutomatically,
          isFalse,
          reason: '自动暂停后不会自己恢复，等红灯就可能断掉',
        );
        expect(s.showBackgroundLocationIndicator, isTrue);
        expect(s.activityType, ActivityType.fitness);
      }
    });

    test('ios 参数不传时（默认 false）不会给出 iOS 设置', () {
      final s = locationSettingsFor(WalkSamplingMode.standard, android: false);

      expect(s, isNot(isA<AppleSettings>()));
    });

    test('非 Android：只有精度和距离过滤', () {
      final s = locationSettingsFor(WalkSamplingMode.saver, android: false);

      expect(s, isNot(isA<AndroidSettings>()));
      expect(s.accuracy, LocationAccuracy.high);
      expect(s.distanceFilter, 3);
    });
  });

  group('名称与还原', () {
    test('fromName 认识三个模式', () {
      expect(WalkSamplingMode.fromName('saver'), WalkSamplingMode.saver);
      expect(WalkSamplingMode.fromName('standard'), WalkSamplingMode.standard);
      expect(WalkSamplingMode.fromName('precise'), WalkSamplingMode.precise);
    });

    test('空值和不认识的值回到标准', () {
      expect(WalkSamplingMode.fromName(null), WalkSamplingMode.standard);
      expect(WalkSamplingMode.fromName(''), WalkSamplingMode.standard);
      expect(WalkSamplingMode.fromName('turbo'), WalkSamplingMode.standard);
    });

    test('每个模式的名字都能还原成自己', () {
      for (final mode in WalkSamplingMode.values) {
        expect(WalkSamplingMode.fromName(mode.name), mode);
      }
    });

    test('文案齐全，记录页按钮的文字不超过 5 个字', () {
      for (final mode in WalkSamplingMode.values) {
        expect(mode.label, isNotEmpty);
        expect(mode.description, isNotEmpty);
        expect(mode.panelLabel.length, lessThanOrEqualTo(5));
      }
      expect(WalkSamplingMode.precise.panelLabel, '高精度');
    });
  });
}
