import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/widgets/curved_navigation_bar.dart';
import 'package:autivo/l10n/translations/strings.g.dart';
import 'package:autivo/presentation/views/shell/main_shell.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('main shell provides a finite height for unbounded parents', (
    tester,
  ) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: ShadApp(
          theme: buildLightTheme(),
          home: SingleChildScrollView(
            child: MainShell(
              location: '/garage',
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CurvedNavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
