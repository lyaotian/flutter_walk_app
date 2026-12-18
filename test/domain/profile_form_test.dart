import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/profile_form.dart';

void main() {
  group('解析', () {
    test('普通数字、前后空格', () {
      expect(parseNumber('68.5'), 68.5);
      expect(parseNumber(' 68 '), 68);
    });

    test('全角数字和全角句点（日语、中文输入法）', () {
      expect(parseNumber('６８．５'), 68.5);
      expect(parseInteger('３４'), 34);
    });

    test('逗号小数', () {
      expect(parseNumber('68,5'), 68.5);
    });

    test('空串、文字、NaN、无穷大都解析失败', () {
      expect(parseNumber(''), isNull);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('NaN'), isNull);
      expect(parseNumber('Infinity'), isNull);
    });

    test('整数不接受小数', () {
      expect(parseInteger('34.5'), isNull);
      expect(parseInteger(''), isNull);
    });
  });

  group('体重（必填）', () {
    test('空和非数字', () {
      expect(validateWeight(''), '请填写体重');
      expect(validateWeight('   '), '请填写体重');
      expect(validateWeight('abc'), '请输入数字');
    });

    test('范围 20–300 kg，含边界', () {
      expect(validateWeight('19.9'), contains('体重应在'));
      expect(validateWeight('20'), isNull);
      expect(validateWeight('68'), isNull);
      expect(validateWeight('300'), isNull);
      expect(validateWeight('300.1'), contains('体重应在'));
      expect(validateWeight('0'), contains('体重应在'));
      expect(validateWeight('-5'), contains('体重应在'));
    });
  });

  group('身高（选填）', () {
    test('留空没有错误', () {
      expect(validateHeight(''), isNull);
    });

    test('范围 80–250 cm，含边界', () {
      expect(validateHeight('79'), contains('身高应在'));
      expect(validateHeight('80'), isNull);
      expect(validateHeight('250'), isNull);
      expect(validateHeight('251'), contains('身高应在'));
      expect(validateHeight('x'), '请输入数字');
    });
  });

  group('年龄（选填）', () {
    test('留空没有错误', () {
      expect(validateAge(''), isNull);
    });

    test('整数，范围 5–120 岁，含边界', () {
      expect(validateAge('4'), contains('年龄应在'));
      expect(validateAge('5'), isNull);
      expect(validateAge('120'), isNull);
      expect(validateAge('121'), contains('年龄应在'));
      expect(validateAge('34.5'), '请输入整数');
    });
  });

  group('applyProfileEdit', () {
    const existing = UserProfileData(
      weightKg: 70,
      heightCm: 170,
      age: 40,
      sex: Sex.female,
      unitSystem: UnitSystem.imperial,
      noiseEnabled: true,
      temperatureEnabled: false,
      autoGaitEnabled: false,
      splitAtMidnight: true,
    );

    test('没有旧资料时其他设置用默认值', () {
      final p = applyProfileEdit(null, weightKg: 68);

      expect(p.weightKg, 68);
      expect(p.heightCm, isNull);
      expect(p.age, isNull);
      expect(p.sex, isNull);
      expect(p.unitSystem, UnitSystem.metric);
      expect(p.noiseEnabled, isFalse);
      expect(p.temperatureEnabled, isTrue);
      expect(p.autoGaitEnabled, isTrue);
      expect(p.splitAtMidnight, isFalse);
    });

    test('改资料时，单位、噪音、气温等其他设置原样保留', () {
      final p = applyProfileEdit(
        existing,
        weightKg: 65,
        heightCm: 168,
        age: 41,
        sex: Sex.female,
      );

      expect(p.unitSystem, UnitSystem.imperial);
      expect(p.noiseEnabled, isTrue);
      expect(p.temperatureEnabled, isFalse);
      expect(p.autoGaitEnabled, isFalse);
      expect(p.splitAtMidnight, isTrue);
    });

    test('把身高、年龄、性别清空，保存后就是空（copyWith 做不到这一点）', () {
      final p = applyProfileEdit(existing, weightKg: 70);

      expect(p.heightCm, isNull);
      expect(p.age, isNull);
      expect(p.sex, isNull);
    });

    test('体重和身高保留一位小数', () {
      final p = applyProfileEdit(null, weightKg: 68.54, heightCm: 172.46);
      expect(p.weightKg, 68.5);
      expect(p.heightCm, 172.5);
      expect(applyProfileEdit(null, weightKg: 68.56).weightKg, 68.6);
    });
  });

  test('fmtNumber1：整数不带小数点', () {
    expect(fmtNumber1(68), '68');
    expect(fmtNumber1(68.5), '68.5');
    expect(fmtNumber1(172.0), '172');
  });

  test('sexLabel', () {
    expect(sexLabel(Sex.male), '男');
    expect(sexLabel(Sex.female), '女');
    expect(sexLabel(Sex.undisclosed), '不透露');
    expect(sexLabel(null), '—');
  });
}
