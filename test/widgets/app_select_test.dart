import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/widgets/app_select.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('LabeledSelect lays out inside a narrow parent', (tester) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: SizedBox(
            width: 80,
            child: LabeledSelect<String?>(
              value: null,
              placeholder: 'All governorates',
              items: const [
                (null, 'All governorates'),
                ('Tunis', 'Tunis'),
              ],
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(ShadSelect<String?>), findsOneWidget);
    expect(tester.getSize(find.byType(ShadSelect<String?>)).width, lessThanOrEqualTo(80));
  });

  testWidgets('LabeledSelect respects explicit width bounds', (tester) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: LabeledSelect<String>(
            value: 'Tunis',
            minWidth: 140,
            maxWidth: 240,
            items: const [('Tunis', 'Tunis')],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final width = tester.getSize(find.byType(ShadSelect<String>)).width;
    expect(width, greaterThanOrEqualTo(140));
    expect(width, lessThanOrEqualTo(240));
  });
}
