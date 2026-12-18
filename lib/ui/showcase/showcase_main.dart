import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'showcase_page.dart';

void main() => runApp(const _ShowcaseApp());

class _ShowcaseApp extends StatelessWidget {
  const _ShowcaseApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '步行记录 · 组件展示',
    debugShowCheckedModeBanner: false,
    theme: buildWalkTheme(),
    home: const WalkShowcasePage(),
  );
}
