import 'package:flutter/services.dart' show TextInputFormatter, TextInputType;
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../utils/formatters.dart';

/// Visual reproduction of an official Tunisian registration plate:
/// `XXX تونس XXXX` in bold white on a black plate with a thin white border.
class TunisianPlate extends StatelessWidget {
  const TunisianPlate({
    required this.plate,
    this.size = TunisianPlateSize.medium,
    super.key,
  });

  final String plate;
  final TunisianPlateSize size;

  @override
  Widget build(BuildContext context) {
    final normalized = normalizeTunisianPlate(plate);
    final series = normalized != null ? normalized.split(' تونس ').first : '';
    final registration = normalized != null
        ? normalized.split(' تونس ').last
        : '';
    final isLegacy = normalized == null;
    final config = _plateConfig(size);

    return Semantics(
      label: normalized ?? plate,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: size == TunisianPlateSize.large ? 220 : 160,
        ),
        child: _PlateFrame(
          height: config.height,
          radius: config.radius,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLegacy)
                  _PlateDigits(
                    text: plate.trim().isEmpty ? '—' : plate.trim(),
                    fontSize: config.fontSize,
                    letterSpacing: 1.2,
                  )
                else ...[
                  _PlateDigits(
                    text: series,
                    fontSize: config.fontSize,
                    letterSpacing: 1.2,
                  ),
                  _TunisiaLabel(
                    fontSize: config.fontSize * .9,
                    horizontal: size == TunisianPlateSize.large ? 10 : 7,
                  ),
                  _PlateDigits(
                    text: registration,
                    fontSize: config.fontSize,
                    letterSpacing: 1.2,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum TunisianPlateSize { compact, medium, large }

class TunisianPlateField extends StatefulWidget {
  const TunisianPlateField({
    required this.controller,
    this.label,
    this.hint = '241 تونس 1234',
    this.size = TunisianPlateSize.large,
    this.validator,
    this.onChanged,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String hint;
  final TunisianPlateSize size;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  State<TunisianPlateField> createState() => _TunisianPlateFieldState();
}

class _TunisianPlateFieldState extends State<TunisianPlateField> {
  late final FocusNode _focusNode = FocusNode()..addListener(_onFocus);
  final GlobalKey<FormFieldState<String>> _fieldKey =
      GlobalKey<FormFieldState<String>>();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _focusNode
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  void _onControllerChanged() {
    if (!mounted) return;
    _fieldKey.currentState?.didChange(widget.controller.text);
    setState(() {});
  }

  String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final config = _plateConfig(widget.size);
    return FormField<String>(
      key: _fieldKey,
      initialValue: widget.controller.text,
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(widget.controller.text),
      enabled: widget.enabled,
      builder: (state) {
        final hasError = state.hasError;
        final focused = _focusNode.hasFocus;
        final digits = _digits(widget.controller.text);
        final series = digits.substring(0, digits.length.clamp(0, 3));
        final reg = digits.length > 3
            ? digits.substring(3, digits.length.clamp(3, 7))
            : '';
        final seriesDisplay = series.padRight(3, '_');
        final regDisplay = reg.padRight(4, '_');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              Text(
                widget.label!,
                style: theme.textTheme.small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.foreground,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Semantics(
              textField: true,
              label: widget.label ?? widget.hint,
              value: widget.controller.text,
              child: GestureDetector(
                onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: widget.size == TunisianPlateSize.large
                            ? 220
                            : 160,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            config.radius + 2,
                          ),
                          boxShadow: focused
                              ? [
                                  BoxShadow(
                                    color: theme.colorScheme.ring.withValues(
                                      alpha: .35,
                                    ),
                                    blurRadius: 0,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                          border: hasError
                              ? Border.all(
                                  color: theme.colorScheme.destructive,
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: _PlateFrame(
                          height: config.height,
                          radius: config.radius,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _PlateDigits(
                                  text: seriesDisplay,
                                  fontSize: config.fontSize,
                                  letterSpacing: 1.2,
                                  dimPlaceholders: true,
                                ),
                                _TunisiaLabel(
                                  fontSize: config.fontSize * .9,
                                  horizontal:
                                      widget.size == TunisianPlateSize.large
                                      ? 10
                                      : 7,
                                ),
                                _PlateDigits(
                                  text: regDisplay,
                                  fontSize: config.fontSize,
                                  letterSpacing: 1.2,
                                  dimPlaceholders: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Hidden input captures keyboard while plate shows the value.
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0,
                        child: EditableText(
                          controller: widget.controller,
                          focusNode: _focusNode,
                          style: const TextStyle(
                            color: Color(0x00000000),
                            fontSize: 1,
                          ),
                          cursorColor: const Color(0x00000000),
                          backgroundCursorColor: const Color(0x00000000),
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: false,
                            decimal: false,
                          ),
                          inputFormatters: const <TextInputFormatter>[
                            TunisianPlateInputFormatter(),
                          ],
                          enableInteractiveSelection: false,
                          onChanged: (v) {
                            state.didChange(v);
                            widget.onChanged?.call(v);
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 6),
              Text(
                state.errorText!,
                style: theme.textTheme.small.copyWith(
                  color: theme.colorScheme.destructive,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

({double height, double fontSize, double radius}) _plateConfig(
  TunisianPlateSize size,
) => switch (size) {
  TunisianPlateSize.compact => (height: 30.0, fontSize: 13.0, radius: 4.0),
  TunisianPlateSize.medium => (height: 40.0, fontSize: 18.0, radius: 5.0),
  TunisianPlateSize.large => (height: 54.0, fontSize: 25.0, radius: 7.0),
};

class _PlateFrame extends StatelessWidget {
  const _PlateFrame({
    required this.height,
    required this.radius,
    required this.child,
  });
  final double height;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B1E22), Color(0xFF0A0B0D)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xFFF5F5F5), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PlateDigits extends StatelessWidget {
  const _PlateDigits({
    required this.text,
    required this.fontSize,
    required this.letterSpacing,
    this.dimPlaceholders = false,
  });
  final String text;
  final double fontSize;
  final double letterSpacing;
  final bool dimPlaceholders;

  @override
  Widget build(BuildContext context) {
    if (!dimPlaceholders) {
      return Text(
        text,
        style: TextStyle(
          color: const Color(0xFFFFFFFF),
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: letterSpacing,
          fontFeatures: const [FontFeature.tabularFigures()],
          height: 1,
        ),
      );
    }
    // Render char-by-char so placeholders look dimmed.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final ch in text.split(''))
          Text(
            ch,
            style: TextStyle(
              color: ch == '_'
                  ? const Color(0x66FFFFFF)
                  : const Color(0xFFFFFFFF),
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: letterSpacing,
              fontFeatures: const [FontFeature.tabularFigures()],
              height: 1,
            ),
          ),
      ],
    );
  }
}

class _TunisiaLabel extends StatelessWidget {
  const _TunisiaLabel({required this.fontSize, required this.horizontal});
  final double fontSize;
  final double horizontal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal),
      child: Text(
        'تونس',
        textDirection: TextDirection.rtl,
        style: TextStyle(
          color: const Color(0xFFFFFFFF),
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
