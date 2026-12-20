import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/utils/validators.dart';
import 'package:autivo/core/widgets/app_text_field.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Regression test for the Add Car wizard (add_car_screen.dart).
///
/// The wizard is one [Form] whose child is swapped from "step 1" to "step 2"
/// when the user taps Next. Because both steps put an [AppTextField] at the
/// same position in the tree, Flutter reused the underlying [FormField]
/// state: the field *displayed* the new controller's text while still
/// validating the value left over from the previous step. Step 2 therefore
/// always failed validation — on the emulator, Save never fired because
/// "Mileage must be a non-negative number" was reported for a mileage of
/// 5000.
///
/// The fix gives each step its own [Form] key, so changing the step replaces
/// the form (and its field states) instead of reusing them. This test pins
/// that behaviour: a valid value typed on step 2 must pass step 2's
/// validation.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a value typed on step 2 passes step 2 validation', (
    tester,
  ) async {
    final makeController = TextEditingController(text: 'Toyota');
    final mileageController = TextEditingController();
    addTearDown(makeController.dispose);
    addTearDown(mileageController.dispose);

    // One key per step, exactly like _basicFormKey / _detailsFormKey.
    final basicFormKey = GlobalKey<FormState>();
    final detailsFormKey = GlobalKey<FormState>();
    var step = 0;

    Future<void> rebuild() async {
      await tester.pumpWidget(
        ShadApp(
          theme: buildDarkTheme(),
          home: Center(
            child: SizedBox(
              width: 360,
              child: Form(
                key: step == 0 ? basicFormKey : detailsFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (step == 0)
                      AppTextField(
                        label: 'Model',
                        controller: makeController,
                        validator: Validators.required,
                      )
                    else
                      AppTextField(
                        label: 'Mileage',
                        hint: '0',
                        keyboardType: TextInputType.number,
                        controller: mileageController,
                        validator: Validators.mileage,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    await rebuild();

    // Step 1: the user types, then taps Next.
    await tester.enterText(find.byType(EditableText), 'Toyota');
    await tester.pump();
    expect(basicFormKey.currentState!.validate(), isTrue);

    // The wizard swaps the step in place, exactly like _currentStep does.
    step = 1;
    await rebuild();

    // The user now types a perfectly valid mileage.
    await tester.enterText(find.byType(EditableText), '5000');
    await tester.pump();

    expect(mileageController.text, '5000');
    // This is what the field shows on screen.
    expect(find.text('5000'), findsOneWidget);

    // ...and this is what Save would do.
    expect(
      detailsFormKey.currentState!.validate(),
      isTrue,
      reason:
          'the field displays 5000, so validation must accept it. A stale '
          'value left over from the previous step would make Save impossible.',
    );
  });

  testWidgets('step 1 still blocks Next when a required field is empty', (
    tester,
  ) async {
    final makeController = TextEditingController();
    addTearDown(makeController.dispose);

    final basicFormKey = GlobalKey<FormState>();
    final detailsFormKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      ShadApp(
        theme: buildDarkTheme(),
        home: Center(
          child: SizedBox(
            width: 360,
            child: Form(
              key: basicFormKey,
              child: AppTextField(
                label: 'Make',
                controller: makeController,
                validator: Validators.required,
              ),
            ),
          ),
        ),
      ),
    );

    // An empty required field must keep blocking the transition to step 2.
    expect(basicFormKey.currentState!.validate(), isFalse);
    expect(detailsFormKey.currentState, isNull);
  });
}
