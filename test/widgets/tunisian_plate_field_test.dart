import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/utils/validators.dart';
import 'package:autivo/core/widgets/tunisian_plate.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<FormState> pumpPlate(
    WidgetTester tester, {
    required TextEditingController controller,
  }) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: SizedBox(
            width: 360,
            child: Form(
              key: key,
              child: TunisianPlateField(
                controller: controller,
                label: 'License Plate',
                validator: Validators.licensePlate,
              ),
            ),
          ),
        ),
      ),
    );
    return key.currentState!;
  }

  testWidgets('starts empty with placeholders and blocks empty validation', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpPlate(tester, controller: controller);

    expect(controller.text, isEmpty);
    expect(find.text('تونس'), findsOneWidget);
    expect(find.text('_'), findsNWidgets(7));
    expect(form.validate(), isFalse);
  });

  testWidgets('typing 7 digits fills the plate and passes validation', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpPlate(tester, controller: controller);

    await tester.tap(find.byType(TunisianPlateField));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), '2411234');
    await tester.pump();

    expect(controller.text, '241 تونس 1234');
    expect(find.text('تونس'), findsOneWidget);
    expect(find.text('_'), findsNothing);
    expect(form.validate(), isTrue);
  });

  testWidgets('rejects an incomplete plate', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpPlate(tester, controller: controller);

    await tester.enterText(find.byType(EditableText), '24112');
    await tester.pump();

    expect(form.validate(), isFalse);
  });

  testWidgets('shows and validates a plate prefilled on the controller', (
    tester,
  ) async {
    final controller = TextEditingController(text: '241 تونس 1234');
    addTearDown(controller.dispose);
    final form = await pumpPlate(tester, controller: controller);

    expect(find.text('تونس'), findsOneWidget);
    expect(find.text('_'), findsNothing);
    expect(form.validate(), isTrue);
  });
}
