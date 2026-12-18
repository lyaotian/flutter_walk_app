import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/data/repo/repositories.dart';
import 'package:flutter_walk_app/location/battery_optimization.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/pages/onboarding_page.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:flutter_walk_app/ui/components/onboarding_art.dart';
import 'package:flutter_walk_app/ui/components/weight_ruler.dart';
import 'package:material_ui/material_ui.dart';

import '../support/ui_test_helpers.dart';

class FakeProfiles implements ProfileRepository {
  FakeProfiles([this.value]);

  UserProfileData? value;
  int saves = 0;
  bool fail = false;

  @override
  Future<UserProfileData?> get() async => value;

  @override
  Future<void> save(UserProfileData profile) async {
    if (fail) throw StateError('写入失败');
    saves++;
    value = profile;
  }

  @override
  Stream<UserProfileData?> watch() => Stream.value(value);
}

class Harness {
  Harness({
    FakeProfiles? profiles,
    FakeLocations? locations,
    FakeBattery? battery,
  }) : profiles = profiles ?? FakeProfiles(),
       locations =
           locations ?? FakeLocations(status: WalkLocationStatus.denied),
       battery =
           battery ?? FakeBattery(status: WalkBatteryStatus.restricted);

  final FakeProfiles profiles;
  final FakeLocations locations;
  final FakeBattery battery;
  int done = 0;

  Future<void> pump(WidgetTester tester, {bool android = true}) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWalkTheme(),
        home: OnboardingPage(
          profile: profiles,
          locations: locations,
          battery: android ? battery : null,
          android: android,
          onDone: () => done++,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }
}

/// 翻页动画 250 ms，多等一点让它走完
Future<void> pumpPage(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await pumpPage(tester);
}

/// 在某段文字上左右滑动翻页（不从刻度尺上开始，免得被刻度尺接走）
Future<void> swipe(WidgetTester tester, String onText, double dx) async {
  await tester.drag(find.text(onText), Offset(dx, 0));
  await pumpPage(tester);
}

const permissionsTitle = '开始之前，先说明要用到哪些权限';

String weightText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('onboardingWeight'))).data!;

Finder stepDots(int step, int of) =>
    find.byKey(ValueKey('onboarding-step-$step-of-$of'));

const weightTitle = '填写体重，用来估算卡路里';
const batteryTitle = '让记录在锁屏后也不中断';

void main() {
  group('第一步：权限说明', () {
    testWidgets('Android：共三步，列出四项权限，麦克风写明可选、不录音', (tester) async {
      await Harness().pump(tester);

      expect(stepDots(1, 3), findsOneWidget);
      expect(find.text('开始之前，先说明要用到哪些权限'), findsOneWidget);
      expect(find.text('位置（含后台）'), findsOneWidget);
      expect(find.text('必需'), findsOneWidget);
      expect(find.text('运动与健身'), findsOneWidget);
      expect(find.text('麦克风'), findsOneWidget);
      expect(find.text('可选 · 默认关'), findsOneWidget);
      expect(find.textContaining('不录音'), findsOneWidget);
      expect(find.text('通知'), findsOneWidget);
      expect(find.textContaining('拒绝后无法记录轨迹'), findsOneWidget);
      expect(find.text('授予位置权限'), findsOneWidget);
      expect(find.text('稍后'), findsOneWidget);
      expect(find.byType(WalkOnboardingArt), findsOneWidget, reason: '顶部插画');
      expect(find.byType(AppBar), findsNothing, reason: '设计稿没有标题栏');
    });

    testWidgets('iPhone：共两步，没有通知这一项，提示状态栏蓝色指示', (tester) async {
      await Harness().pump(tester, android: false);

      expect(stepDots(1, 2), findsOneWidget);
      expect(find.text('通知'), findsNothing);
      expect(find.textContaining('蓝色的定位指示'), findsOneWidget);
    });

    testWidgets('点「授予位置权限」：只请求位置一次，然后进入填体重', (tester) async {
      final h = Harness(
        locations: FakeLocations(
          status: WalkLocationStatus.denied,
          afterRequest: WalkLocationStatus.whileInUse,
        ),
      );
      await h.pump(tester);

      await tapText(tester, '授予位置权限');

      expect(h.locations.requests, 1);
      expect(find.text(weightTitle), findsOneWidget);
      expect(stepDots(2, 3), findsOneWidget);
    });

    testWidgets('拒绝了位置权限也能继续，并提示以后在设置里打开', (tester) async {
      final h = Harness(
        locations: FakeLocations(status: WalkLocationStatus.denied),
      );
      await h.pump(tester);

      await tapText(tester, '授予位置权限');

      expect(find.textContaining('之后在设置里打开'), findsOneWidget);
      expect(find.text(weightTitle), findsOneWidget);
    });

    testWidgets('点「稍后」：不请求，直接下一步', (tester) async {
      final h = Harness();
      await h.pump(tester);

      await tapText(tester, '稍后');

      expect(h.locations.requests, 0);
      expect(find.text(weightTitle), findsOneWidget);
    });

    testWidgets('已经有位置权限：显示已允许，主按钮是下一步，不再请求', (tester) async {
      final h = Harness(
        locations: FakeLocations(status: WalkLocationStatus.whileInUse),
      );
      await h.pump(tester);

      expect(find.text('已允许'), findsOneWidget);
      await tapText(tester, '下一步');

      expect(h.locations.requests, 0);
      expect(find.text(weightTitle), findsOneWidget);
    });

    testWidgets('被永久拒绝：主按钮去系统设置，停在这一步', (tester) async {
      final h = Harness(
        locations: FakeLocations(status: WalkLocationStatus.permanentlyDenied),
      );
      await h.pump(tester);

      await tapText(tester, '去系统设置');

      expect(h.locations.settingsOpened, 1);
      expect(h.locations.requests, 0);
      expect(stepDots(1, 3), findsOneWidget);
    });
  });

  group('第二步：体重', () {
    Future<Harness> toWeight(WidgetTester tester, {FakeProfiles? p, bool android = true}) async {
      final h = Harness(profiles: p);
      await h.pump(tester, android: android);
      await tapText(tester, '稍后');
      return h;
    }

    testWidgets('没有资料：从 60.0 kg 开始，没有插画，左上角是返回', (tester) async {
      await toWeight(tester);

      expect(weightText(tester), '60.0');
      expect(find.byType(WalkOnboardingArt), findsNothing);
      expect(find.byTooltip('上一步'), findsOneWidget);
    });

    testWidgets('向左拖刻度尺体重变大，向右拖变小', (tester) async {
      await toWeight(tester);

      await tester.drag(find.byType(WalkWeightRuler), const Offset(-200, 0));
      await tester.pump();
      final heavier = double.parse(weightText(tester));
      expect(heavier, greaterThan(60));

      await tester.drag(find.byType(WalkWeightRuler), const Offset(400, 0));
      await tester.pump();
      expect(double.parse(weightText(tester)), lessThan(heavier));
    });

    testWidgets('已有资料：预填体重、身高、年龄、性别', (tester) async {
      await toWeight(
        tester,
        p: FakeProfiles(
          const UserProfileData(
            weightKg: 72.5,
            heightCm: 175,
            age: 30,
            sex: Sex.female,
          ),
        ),
      );

      expect(weightText(tester), '72.5');
      expect(find.widgetWithText(TextField, '175'), findsOneWidget);
      expect(find.widgetWithText(TextField, '30'), findsOneWidget);
      final seg = tester.widget<SegmentedButton<Sex>>(
        find.byType(SegmentedButton<Sex>),
      );
      expect(seg.selected, {Sex.female});
    });

    testWidgets('下一步：保存体重和选填项，进入电池这一步', (tester) async {
      final h = await toWeight(tester);
      await tester.drag(find.byType(WalkWeightRuler), const Offset(-100, 0));
      await tester.pump();
      final shown = double.parse(weightText(tester));
      await tester.enterText(find.byKey(const Key('onboardingHeight')), '172');
      await tester.enterText(find.byKey(const Key('onboardingAge')), '34');
      await tester.tap(find.text('男'));
      await tester.pump();

      await tapText(tester, '下一步');

      expect(h.profiles.saves, 1);
      expect(h.profiles.value!.weightKg, shown, reason: '保存的就是屏幕上显示的数');
      expect(h.profiles.value!.heightCm, 172);
      expect(h.profiles.value!.age, 34);
      expect(h.profiles.value!.sex, Sex.male);
      expect(find.text(batteryTitle), findsOneWidget);
    });

    testWidgets('已有资料：保存时保留单位、噪音等其他设置', (tester) async {
      final h = await toWeight(
        tester,
        p: FakeProfiles(
          const UserProfileData(weightKg: 70, noiseEnabled: true),
        ),
      );

      await tapText(tester, '下一步');

      expect(h.profiles.value!.weightKg, 70);
      expect(h.profiles.value!.noiseEnabled, isTrue);
    });

    testWidgets('身高填错：显示错误，不保存，停在这一步', (tester) async {
      final h = await toWeight(tester);
      await tester.enterText(find.byKey(const Key('onboardingHeight')), '30');

      await tapText(tester, '下一步');

      expect(find.textContaining('身高应在'), findsOneWidget);
      expect(h.profiles.saves, 0);
      expect(find.text(weightTitle), findsOneWidget);
    });

    testWidgets('保存失败：提示，停在这一步', (tester) async {
      final h = await toWeight(tester, p: FakeProfiles()..fail = true);

      await tapText(tester, '下一步');

      expect(find.textContaining('保存失败'), findsOneWidget);
      expect(find.text(weightTitle), findsOneWidget);
      expect(h.done, 0);
    });

    testWidgets('iPhone：体重是最后一步，按钮是完成', (tester) async {
      final h = await toWeight(tester, android: false);

      await tapText(tester, '完成');

      expect(h.profiles.saves, 1);
      expect(h.done, 1);
    });

    testWidgets('「上一步」回到权限说明', (tester) async {
      await toWeight(tester);

      await tester.tap(find.byTooltip('上一步'));
      await pumpPage(tester);

      expect(find.text(permissionsTitle), findsOneWidget);
      expect(stepDots(1, 3), findsOneWidget);
    });
  });

  group('第三步：电池', () {
    Future<Harness> toBattery(WidgetTester tester, FakeBattery battery) async {
      final h = Harness(battery: battery);
      await h.pump(tester);
      await tapText(tester, '稍后');
      await tapText(tester, '下一步');
      expect(find.text(batteryTitle), findsOneWidget);
      expect(find.byType(WalkOnboardingArt), findsOneWidget, reason: '顶部插画');
      expect(stepDots(3, 3), findsOneWidget);
      return h;
    }

    testWidgets('点「去设置」：请求一次，然后完成引导', (tester) async {
      final h = await toBattery(
        tester,
        FakeBattery(
          status: WalkBatteryStatus.restricted,
          afterRequest: WalkBatteryStatus.unrestricted,
        ),
      );

      await tapText(tester, '去设置');

      expect(h.battery.requests, 1);
      expect(h.done, 1);
    });

    testWidgets('点「跳过」：不请求，也能完成', (tester) async {
      final h = await toBattery(
        tester,
        FakeBattery(status: WalkBatteryStatus.restricted),
      );

      await tapText(tester, '跳过');

      expect(h.battery.requests, 0);
      expect(h.done, 1);
    });

    testWidgets('已经不受限制：显示状态，主按钮是完成', (tester) async {
      final h = await toBattery(
        tester,
        FakeBattery(status: WalkBatteryStatus.unrestricted),
      );

      expect(find.text('已允许'), findsOneWidget);
      await tapText(tester, '完成');

      expect(h.battery.requests, 0);
      expect(h.done, 1);
    });
  });

  group('左右滑动翻页', () {
    testWidgets('权限页向左滑：到体重页，不请求权限（等于「稍后」）', (tester) async {
      final h = Harness();
      await h.pump(tester);

      await swipe(tester, permissionsTitle, -300);

      expect(find.text(weightTitle), findsOneWidget);
      expect(stepDots(2, 3), findsOneWidget);
      expect(h.locations.requests, 0);
    });

    testWidgets('体重页向右滑：回到权限页', (tester) async {
      await Harness().pump(tester);
      await swipe(tester, permissionsTitle, -300);

      await swipe(tester, weightTitle, 300);

      expect(find.text(permissionsTitle), findsOneWidget);
      expect(stepDots(1, 3), findsOneWidget);
    });

    testWidgets('第一页向右滑：留在第一页', (tester) async {
      await Harness().pump(tester);

      await swipe(tester, permissionsTitle, 300);

      expect(find.text(permissionsTitle), findsOneWidget);
      expect(stepDots(1, 3), findsOneWidget);
    });

    testWidgets('体重页向左滑：和点「下一步」一样保存体重，进入电池页', (tester) async {
      final h = Harness();
      await h.pump(tester);
      await swipe(tester, permissionsTitle, -300);

      await swipe(tester, weightTitle, -300);

      expect(find.text(batteryTitle), findsOneWidget);
      expect(stepDots(3, 3), findsOneWidget);
      expect(h.profiles.saves, 1);
      expect(h.profiles.value!.weightKg, 60);
    });

    testWidgets('选填项有错时向左滑：不保存，退回体重页并显示错误', (tester) async {
      final h = Harness();
      await h.pump(tester);
      await swipe(tester, permissionsTitle, -300);
      await tester.enterText(find.byKey(const Key('onboardingAge')), '999');

      await swipe(tester, weightTitle, -300);

      expect(h.profiles.saves, 0);
      expect(find.text(weightTitle), findsOneWidget);
      expect(stepDots(2, 3), findsOneWidget);
      expect(find.textContaining('年龄应在'), findsOneWidget);
    });

    testWidgets('最后一页再向左滑：不会完成引导', (tester) async {
      final h = Harness();
      await h.pump(tester);
      await swipe(tester, permissionsTitle, -300);
      await swipe(tester, weightTitle, -300);

      await swipe(tester, batteryTitle, -300);

      expect(find.text(batteryTitle), findsOneWidget);
      expect(h.done, 0);
    });

    testWidgets('在刻度尺上左右拖：只改体重，不翻页', (tester) async {
      await Harness().pump(tester);
      await swipe(tester, permissionsTitle, -300);

      await tester.drag(find.byType(WalkWeightRuler), const Offset(-300, 0));
      await pumpPage(tester);

      expect(find.text(weightTitle), findsOneWidget);
      expect(stepDots(2, 3), findsOneWidget);
      expect(double.parse(weightText(tester)), greaterThan(60));
    });

    testWidgets('点按钮翻页时只保存一次，不会因为翻页再保存', (tester) async {
      final h = Harness();
      await h.pump(tester);
      await tapText(tester, '稍后');

      await tapText(tester, '下一步');

      expect(find.text(batteryTitle), findsOneWidget);
      expect(h.profiles.saves, 1);
    });
  });

  testWidgets('窄屏也不溢出', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 1136);
    addTearDown(tester.view.reset);
    final h = Harness();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWalkTheme(),
        home: OnboardingPage(
          profile: h.profiles,
          locations: h.locations,
          battery: h.battery,
          android: true,
          onDone: () {},
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tapText(tester, '稍后');
    expect(tester.takeException(), isNull);
    await tapText(tester, '下一步');
    expect(tester.takeException(), isNull);
  });
}
