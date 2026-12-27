import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/widgets/app_button.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fixed-width icon buttons fit without horizontal overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: AppButton(
            onPressed: () {},
            width: 48,
            height: 48,
            child: const HugeIcon(icon: HugeIcons.strokeRoundedSent, size: 20),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
