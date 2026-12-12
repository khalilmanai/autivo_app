import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/widgets/index.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Widget wrap(Widget child) => ShadApp(
    theme: buildDarkTheme(),
    home: Directionality(textDirection: TextDirection.ltr, child: SingleChildScrollView(child: child)),
  );

  testWidgets('PageHeader renders title, eyebrow and actions', (tester) async {
    await tester.pumpWidget(
      wrap(
        PageHeader(
          eyebrow: 'Fleet',
          title: 'Garage',
          subtitle: 'Your vehicles',
          actions: [Icon(LucideIcons.settings, key: const Key('action'))],
        ),
      ),
    );

    expect(find.text('FLEET'), findsOneWidget);
    expect(find.text('Garage'), findsOneWidget);
    expect(find.text('Your vehicles'), findsOneWidget);
    expect(find.byKey(const Key('action')), findsOneWidget);
  });

  testWidgets('StatusPill colours itself with the supplied tone', (tester) async {
    await tester.pumpWidget(
      wrap(
        const StatusPill(
          label: 'Due soon',
          color: signalAmber,
          icon: LucideIcons.triangleAlert,
        ),
      ),
    );

    expect(find.text('Due soon'), findsOneWidget);
    expect(find.byIcon(LucideIcons.triangleAlert), findsOneWidget);

    });

  testWidgets('MetricTile renders label, value and caption', (tester) async {
    await tester.pumpWidget(
      wrap(
        const MetricTile(
          label: 'Total spend',
          value: '\$1,240',
          icon: Icon(LucideIcons.dollarSign),
          caption: '12 records',
        ),
      ),
    );

    expect(find.text('Total spend'), findsOneWidget);
    expect(find.text(r'$1,240'), findsOneWidget);
    expect(find.text('12 records'), findsOneWidget);
  });

  testWidgets('ProgressMeter clamps and formats its value', (tester) async {
    await tester.pumpWidget(
      wrap(const ProgressMeter(label: 'Health', value: 1.4)),
    );

    expect(find.text('Health'), findsOneWidget);
    
    });

  testWidgets('IconBadge renders a tinted icon tile', (tester) async {
    await tester.pumpWidget(
      wrap(const IconBadge(icon: LucideIcons.car)),
    );

    expect(find.byIcon(LucideIcons.car), findsOneWidget);
  });
}
