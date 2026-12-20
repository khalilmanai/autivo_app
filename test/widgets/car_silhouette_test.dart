import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/constants/app_constants.dart';
import 'package:autivo/core/widgets/car_silhouette.dart';
import 'package:autivo/l10n/translations/strings.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('top-down diagram exposes a selectable hotspot for every part', (
    tester,
  ) async {
    final selectedParts = <String>[];

    await tester.pumpWidget(
      TranslationProvider(
        child: ShadApp(
          theme: buildLightTheme(),
          home: Center(
            child: CarSilhouette(parts: const [], onPartTap: selectedParts.add),
          ),
        ),
      ),
    );

    final diagramSize = tester.getSize(find.byType(CarSilhouette));
    expect(diagramSize.height, greaterThan(diagramSize.width));

    for (final partId in ValidPartIds.values) {
      final hotspot = find.byKey(ValueKey('car-part-$partId'));
      expect(hotspot, findsOneWidget, reason: 'Missing hotspot for $partId');
      await tester.tap(hotspot);
      expect(selectedParts.last, partId);
      await tester.pump();
    }

    expect(selectedParts, ValidPartIds.values);
  });
}
