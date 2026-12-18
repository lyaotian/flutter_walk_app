import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../domain/profile_form.dart';

/// 编辑个人资料。保存时返回新的 [UserProfileData]，取消返回 null。
/// 体重必填，身高、年龄、性别选填。
class ProfileEditDialog extends StatefulWidget {
  const ProfileEditDialog({super.key, required this.initial});

  final UserProfileData? initial;

  @override
  State<ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<ProfileEditDialog> {
  late final TextEditingController _weight = TextEditingController(
    text: widget.initial == null ? '' : fmtNumber1(widget.initial!.weightKg),
  );
  late final TextEditingController _height = TextEditingController(
    text: widget.initial?.heightCm == null
        ? ''
        : fmtNumber1(widget.initial!.heightCm!),
  );
  late final TextEditingController _age = TextEditingController(
    text: widget.initial?.age?.toString() ?? '',
  );
  Sex? _sex;
  String? _weightError;
  String? _heightError;
  String? _ageError;

  @override
  void initState() {
    super.initState();
    _sex = widget.initial?.sex;
  }

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  void _save() {
    final weightError = validateWeight(_weight.text);
    final heightError = validateHeight(_height.text);
    final ageError = validateAge(_age.text);
    if (weightError != null || heightError != null || ageError != null) {
      setState(() {
        _weightError = weightError;
        _heightError = heightError;
        _ageError = ageError;
      });
      return;
    }
    Navigator.of(context).pop(
      applyProfileEdit(
        widget.initial,
        weightKg: parseNumber(_weight.text)!,
        heightCm: parseNumber(_height.text),
        age: parseInteger(_age.text),
        sex: _sex,
      ),
    );
  }

  Widget _field({
    required Key fieldKey,
    required TextEditingController controller,
    required String label,
    required String suffix,
    required String? error,
    bool decimal = true,
    bool autofocus = false,
  }) => TextField(
    key: fieldKey,
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix,
      errorText: error,
      border: const OutlineInputBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('个人资料'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '体重用来估算卡路里，必填。其余三项选填，现在还不会参与计算。',
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            _field(
              fieldKey: const Key('weightField'),
              controller: _weight,
              label: '体重',
              suffix: 'kg',
              error: _weightError,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            _field(
              fieldKey: const Key('heightField'),
              controller: _height,
              label: '身高（选填）',
              suffix: 'cm',
              error: _heightError,
            ),
            const SizedBox(height: 16),
            _field(
              fieldKey: const Key('ageField'),
              controller: _age,
              label: '年龄（选填）',
              suffix: '岁',
              error: _ageError,
              decimal: false,
            ),
            const SizedBox(height: 16),
            Text(
              '性别（选填）',
              style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            SegmentedButton<Sex>(
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: Sex.male, label: Text('男')),
                ButtonSegment(value: Sex.female, label: Text('女')),
                ButtonSegment(value: Sex.undisclosed, label: Text('不透露')),
              ],
              selected: _sex == null ? <Sex>{} : <Sex>{_sex!},
              onSelectionChanged: (selection) => setState(
                () => _sex = selection.isEmpty ? null : selection.first,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ],
    );
  }
}
