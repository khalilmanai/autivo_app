import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/utils/validators.dart';
import 'package:autivo/core/widgets/app_text_field.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The Add Car form is a two-step wizard: step 1 is built, then swapped for
/// step 2 when the user taps Next, all inside one [Form]. These tests pin down
/// how AppTextField reports its value to that Form.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<FormState> pumpForm(
    WidgetTester tester, {
    required TextEditingController controller,
    FormFieldValidator<String>? validator,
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
              child: AppTextField(
                label: 'Mileage',
                hint: '0',
                keyboardType: TextInputType.number,
                controller: controller,
                validator: validator,
              ),
            ),
          ),
        ),
      ),
    );
    return key.currentState!;
  }

  testWidgets('a number typed into the field passes its own validator', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpForm(
      tester,
      controller: controller,
      validator: Validators.mileage,
    );

    await tester.enterText(find.byType(EditableText), '5000');
    await tester.pump();

    expect(controller.text, '5000');
    expect(form.validate(), isTrue);
  });

  testWidgets('an empty field is allowed (mileage defaults to 0)', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpForm(
      tester,
      controller: controller,
      validator: Validators.mileage,
    );

    expect(form.validate(), isTrue);
  });

  testWidgets('a non-numeric value is rejected', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpForm(
      tester,
      controller: controller,
      validator: Validators.mileage,
    );

    await tester.enterText(find.byType(EditableText), 'abc');
    await tester.pump();

    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('Mileage must be a non-negative number'), findsOneWidget);
  });

  testWidgets('text set on the controller directly is what gets validated', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final form = await pumpForm(
      tester,
      controller: controller,
      validator: Validators.mileage,
    );

    // Mimics what the wizard does when it prefills a field.
    controller.text = '5000';
    await tester.pump();

    expect(form.validate(), isTrue);
  });
}
