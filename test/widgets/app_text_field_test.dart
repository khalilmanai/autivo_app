import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/widgets/app_button.dart';
import 'package:autivo/core/widgets/app_search_field.dart';
import 'package:autivo/core/widgets/app_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('text fields share a consistent height', (tester) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppTextField(label: 'Email'),
                const AppTextField(
                  label: 'Password',
                  hint: '••••••••',
                  obscureText: true,
                ),
                AppSearchField(hint: 'Search', onChanged: (_) {}),
              ],
            ),
          ),
        ),
      ),
    );

    final inputs = find.byType(CupertinoTextFormFieldRow);
    expect(inputs, findsNWidgets(2));
    expect(find.byType(CupertinoTextField), findsNWidgets(3));
    expect(find.byType(HugeIcon), findsOneWidget);
    final heights = [
      for (var index = 0; index < inputs.evaluate().length; index++)
        tester.getSize(inputs.at(index)).height,
    ];
    expect(heights.toSet(), hasLength(1));
    expect(heights.first, greaterThanOrEqualTo(AppSpacing.compactInputHeight));

    expect(find.text('••••••••'), findsOneWidget);
    final passwordInput = find.descendant(
      of: inputs.at(1),
      matching: find.byType(CupertinoTextField),
    );
    expect(
      tester.widget<CupertinoTextField>(passwordInput).obscureText,
      isTrue,
    );
  });

  testWidgets('search field uses vector icons and clears its query', (
    tester,
  ) async {
    final controller = TextEditingController();
    final changes = <String>[];
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: SizedBox(
            width: 360,
            child: AppSearchField(
              controller: controller,
              hint: 'Search vehicles',
              clearTooltip: 'Clear search',
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(HugeIcon), findsOneWidget);
    expect(
      tester.widget<HugeIcon>(find.byType(HugeIcon)).icon,
      HugeIcons.strokeRoundedSearch01,
    );

    await tester.enterText(find.byType(CupertinoTextField), 'Toyota');
    await tester.pump();
    expect(find.byType(HugeIcon), findsNWidgets(2));
    expect(
      tester
          .widgetList<HugeIcon>(find.byType(HugeIcon))
          .map((icon) => icon.icon),
      contains(HugeIcons.strokeRoundedCancelCircle),
    );

    await tester.tap(find.byType(AppButton));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(changes.last, isEmpty);

    controller.dispose();
  });

  testWidgets('custom password visibility controls update obscuring', (
    tester,
  ) async {
    var obscurePassword = true;
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: StatefulBuilder(
          builder: (context, setState) => AppTextField(
            label: 'Password',
            obscureText: obscurePassword,
            suffixIcon: GestureDetector(
              key: const Key('password-visibility'),
              onTap: () => setState(() {
                obscurePassword = !obscurePassword;
              }),
              child: const Icon(LucideIcons.eye),
            ),
          ),
        ),
      ),
    );

    final input = find.descendant(
      of: find.byType(CupertinoTextFormFieldRow),
      matching: find.byType(CupertinoTextField),
    );
    expect(tester.widget<CupertinoTextField>(input).obscureText, isTrue);

    await tester.tap(find.byKey(const Key('password-visibility')));
    await tester.pump();

    expect(tester.widget<CupertinoTextField>(input).obscureText, isFalse);
  });
}
