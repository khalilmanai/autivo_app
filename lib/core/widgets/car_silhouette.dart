import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/racing_theme.dart';
import '../constants/app_constants.dart';
import '../utils/formatters.dart';

class CarSilhouette extends StatefulWidget {
  final List<Map<String, dynamic>> parts;
  final Function(String partId)? onPartTap;
  final double size;

  const CarSilhouette({
    required this.parts,
    super.key,
    this.onPartTap,
    this.size = 300,
  });

  @override
  State<CarSilhouette> createState() => _CarSilhouetteState();
}

class _CarSilhouetteState extends State<CarSilhouette> {
  static const Map<String, _PartPosition> _partPositions = {
    'body-front': _PartPosition(0.29, 0.08),
    'headlights': _PartPosition(0.5, 0.07),
    'radiator': _PartPosition(0.5, 0.14),
    'battery': _PartPosition(0.25, 0.21),
    'engine': _PartPosition(0.5, 0.24),
    'alternator': _PartPosition(0.75, 0.21),
    'air-filter': _PartPosition(0.25, 0.31),
    'oil-filter': _PartPosition(0.42, 0.31),
    'belts': _PartPosition(0.58, 0.31),
    'cooling': _PartPosition(0.75, 0.31),
    'electrical': _PartPosition(0.25, 0.4),
    'steering': _PartPosition(0.75, 0.4),
    'transmission': _PartPosition(0.5, 0.44),
    'front-left-tire': _PartPosition(0.08, 0.31),
    'front-right-tire': _PartPosition(0.92, 0.31),
    'front-left-brake': _PartPosition(0.16, 0.43),
    'front-right-brake': _PartPosition(0.84, 0.43),
    'front-left-suspension': _PartPosition(0.16, 0.52),
    'front-right-suspension': _PartPosition(0.84, 0.52),
    'interior': _PartPosition(0.5, 0.56),
    'fuel-system': _PartPosition(0.5, 0.66),
    'rear-left-brake': _PartPosition(0.16, 0.63),
    'rear-right-brake': _PartPosition(0.84, 0.63),
    'rear-left-suspension': _PartPosition(0.16, 0.72),
    'rear-right-suspension': _PartPosition(0.84, 0.72),
    'rear-left-tire': _PartPosition(0.08, 0.78),
    'rear-right-tire': _PartPosition(0.92, 0.78),
    'exhaust': _PartPosition(0.5, 0.85),
    'body-rear': _PartPosition(0.29, 0.91),
    'tail-lights': _PartPosition(0.5, 0.93),
  };

  Map<String, String> _getPartStatuses() {
    final map = <String, String>{};
    for (final part in widget.parts) {
      map[part['partId'] as String] = part['status'] as String? ?? 'original';
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final statuses = _getPartStatuses();
    final width = widget.size * 0.64;
    final height = widget.size;
    final locale = Localizations.localeOf(context).languageCode;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CarTopViewPainter(
                theme: theme,
                partPositions: _partPositions,
                partStatuses: statuses,
              ),
            ),
          ),
          for (final partId in ValidPartIds.values)
            Positioned(
              left: width * _partPositions[partId]!.x - _partTapSize / 2,
              top: height * _partPositions[partId]!.y - _partTapSize / 2,
              width: _partTapSize,
              height: _partTapSize,
              child: Semantics(
                label: getPartLabel(partId, locale: locale),
                button: true,
                onTap: widget.onPartTap == null
                    ? null
                    : () => widget.onPartTap!(partId),
                child: GestureDetector(
                  key: ValueKey('car-part-$partId'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onPartTap == null
                      ? null
                      : () => widget.onPartTap!(partId),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const double _partTapSize = 22;

class _PartPosition {
  final double x;
  final double y;
  const _PartPosition(this.x, this.y);
}

class _CarTopViewPainter extends CustomPainter {
  final ShadThemeData theme;
  final Map<String, _PartPosition> partPositions;
  final Map<String, String> partStatuses;

  _CarTopViewPainter({
    required this.theme,
    required this.partPositions,
    required this.partStatuses,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final outline = Paint()
      ..color = theme.colorScheme.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final bodyFill = Paint()
      ..color = theme.colorScheme.card
      ..style = PaintingStyle.fill;
    final detail = Paint()
      ..color = theme.colorScheme.border.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final glassFill = Paint()
      ..color = theme.colorScheme.primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    _drawWheel(canvas, size, width * 0.08, height * 0.31);
    _drawWheel(canvas, size, width * 0.92, height * 0.31);
    _drawWheel(canvas, size, width * 0.08, height * 0.75);
    _drawWheel(canvas, size, width * 0.92, height * 0.75);

    final body = Path()
      ..moveTo(width * 0.5, height * 0.025)
      ..cubicTo(
        width * 0.36,
        height * 0.025,
        width * 0.22,
        height * 0.045,
        width * 0.18,
        height * 0.13,
      )
      ..cubicTo(
        width * 0.13,
        height * 0.2,
        width * 0.14,
        height * 0.28,
        width * 0.14,
        height * 0.34,
      )
      ..lineTo(width * 0.14, height * 0.72)
      ..cubicTo(
        width * 0.14,
        height * 0.82,
        width * 0.18,
        height * 0.91,
        width * 0.26,
        height * 0.95,
      )
      ..cubicTo(
        width * 0.36,
        height * 0.985,
        width * 0.64,
        height * 0.985,
        width * 0.74,
        height * 0.95,
      )
      ..cubicTo(
        width * 0.82,
        height * 0.91,
        width * 0.86,
        height * 0.82,
        width * 0.86,
        height * 0.72,
      )
      ..lineTo(width * 0.86, height * 0.34)
      ..cubicTo(
        width * 0.86,
        height * 0.28,
        width * 0.87,
        height * 0.2,
        width * 0.82,
        height * 0.13,
      )
      ..cubicTo(
        width * 0.78,
        height * 0.045,
        width * 0.64,
        height * 0.025,
        width * 0.5,
        height * 0.025,
      )
      ..close();
    canvas.drawShadow(body, const Color(0x33000000), 4, true);
    canvas.drawPath(body, bodyFill);
    canvas.drawPath(body, outline);

    _drawPanel(
      canvas,
      Rect.fromLTRB(width * 0.23, height * 0.105, width * 0.77, height * 0.27),
      outline,
      radius: 14,
    );
    _drawWindow(
      canvas,
      [
        Offset(width * 0.25, height * 0.29),
        Offset(width * 0.75, height * 0.29),
        Offset(width * 0.69, height * 0.4),
        Offset(width * 0.31, height * 0.4),
      ],
      glassFill,
      detail,
    );
    _drawWindow(
      canvas,
      [
        Offset(width * 0.31, height * 0.62),
        Offset(width * 0.69, height * 0.62),
        Offset(width * 0.75, height * 0.72),
        Offset(width * 0.25, height * 0.72),
      ],
      glassFill,
      detail,
    );
    _drawPanel(
      canvas,
      Rect.fromLTRB(width * 0.23, height * 0.76, width * 0.77, height * 0.9),
      outline,
      radius: 14,
    );

    canvas.drawLine(
      Offset(width * 0.16, height * 0.43),
      Offset(width * 0.84, height * 0.43),
      detail,
    );
    canvas.drawLine(
      Offset(width * 0.16, height * 0.57),
      Offset(width * 0.84, height * 0.57),
      detail,
    );
    canvas.drawLine(
      Offset(width * 0.2, height * 0.44),
      Offset(width * 0.2, height * 0.56),
      detail,
    );
    canvas.drawLine(
      Offset(width * 0.8, height * 0.44),
      Offset(width * 0.8, height * 0.56),
      detail,
    );

    for (final entry in partPositions.entries) {
      final position = entry.value;
      _drawPartIndicator(
        canvas,
        Offset(width * position.x, height * position.y),
        partStatuses[entry.key] ?? 'original',
      );
    }
  }

  void _drawWheel(Canvas canvas, Size size, double x, double y) {
    final rect = Rect.fromCenter(
      center: Offset(x, y),
      width: size.width * 0.12,
      height: size.height * 0.12,
    );
    final tire = Paint()
      ..color = theme.colorScheme.foreground
      ..style = PaintingStyle.fill;
    final rim = Paint()
      ..color = theme.colorScheme.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final wheel = RRect.fromRectAndRadius(rect, const Radius.circular(7));
    canvas.drawRRect(wheel, tire);
    canvas.drawRRect(wheel.deflate(4), rim);
  }

  void _drawPanel(
    Canvas canvas,
    Rect rect,
    Paint outline, {
    required double radius,
  }) {
    final panel = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(
      panel,
      Paint()
        ..color = theme.colorScheme.primary.withValues(alpha: 0.06)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(panel, outline);
  }

  void _drawWindow(
    Canvas canvas,
    List<Offset> points,
    Paint fill,
    Paint outline,
  ) {
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, fill);
    canvas.drawPath(path, outline);
  }

  void _drawPartIndicator(Canvas canvas, Offset center, String status) {
    final color = switch (status) {
      'original' => StatusColors.original,
      'replaced' => StatusColors.replaced,
      'serviced' => StatusColors.serviced,
      'worn' => StatusColors.worn,
      'damaged' => StatusColors.damaged,
      _ => theme.colorScheme.mutedForeground,
    };

    canvas.drawCircle(center, 6, Paint()..color = color);
    canvas.drawCircle(
      center,
      6,
      Paint()
        ..color = theme.colorScheme.card
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _CarTopViewPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      !mapEquals(oldDelegate.partStatuses, partStatuses);
}

class PartStatusLegend extends StatelessWidget {
  final String? locale;

  const PartStatusLegend({super.key, this.locale});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final palette = statusColorsFor(theme.brightness);
    final statuses = [
      ('original', palette['original']!),
      ('replaced', palette['replaced']!),
      ('serviced', palette['serviced']!),
      ('worn', palette['worn']!),
      ('damaged', palette['damaged']!),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: statuses.map((s) {
        final label = getPartStatusLabel(s.$1, locale: locale);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: s.$2, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(label, style: theme.textTheme.small),
          ],
        );
      }).toList(),
    );
  }
}
