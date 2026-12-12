import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';

class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Widget? icon;
  final String? caption;
  final Color? accent;

  const MetricTile({required this.label, required this.value, super.key, this.icon, this.caption, this.accent});

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final a = accent ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: a.withValues(alpha: .08), borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (icon != null) IconTheme(data: IconThemeData(color: a, size: AppIconSize.sm), child: icon!),
        if (icon != null) const SizedBox(height: AppSpacing.xs),
        Text(value, style: tt.large.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.xxs),
        Text(label, style: tt.small),
        if (caption != null) ...[const SizedBox(height: AppSpacing.xxs), Text(caption!, style: tt.muted)],
      ]),
    );
  }
}

class ProgressMeter extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;
  const ProgressMeter({required this.label, required this.value, super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final v = value.clamp(0.0, 1.0);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(label, style: tt.small.copyWith(fontWeight: FontWeight.w600))), Text('${(v * 100).round()}%')]),
      const SizedBox(height: AppSpacing.xs),
      ShadProgress(value: v, minHeight: AppSpacing.xs, color: color ?? scheme.primary),
    ]);
  }
}

class IconBadge extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final double size;
  final double? iconSize;
  final Color? color;

  const IconBadge({super.key, this.icon, this.iconWidget, this.size = AppIconSize.hero, this.iconSize, this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(size * 0.3)),
      child: Center(child: iconWidget ?? (icon != null ? Icon(icon, size: iconSize ?? size * 0.5, color: c) : null)),
    );
  }
}


class PageHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;
  const PageHeader({required this.title, super.key, this.eyebrow, this.subtitle, this.actions = const [], this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(padding: padding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (eyebrow != null) Text(eyebrow!.toUpperCase(), style: tt.muted.copyWith(fontSize: AppTextScale.muted, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: scheme.primary)),
      if (eyebrow != null) const SizedBox(height: AppSpacing.xxs),
      Row(children: [Expanded(child: Text(title, style: tt.h3.copyWith(fontWeight: FontWeight.w800))), ...actions]),
      if (subtitle != null) ...[const SizedBox(height: AppSpacing.xxs), Text(subtitle!, style: tt.muted)],
    ]));
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final Widget? iconWidget;
  const StatusPill({required this.label, super.key, this.color, this.icon, this.iconWidget});

  @override
  Widget build(BuildContext context) {
    final c = color ?? ShadTheme.of(context).colorScheme.primary;
    return Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs), decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(AppRadius.pill)), child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (iconWidget != null) ...[IconTheme(data: IconThemeData(color: c, size: AppIconSize.sm), child: iconWidget!), const SizedBox(width: AppSpacing.xxs)] else if (icon != null) ...[Icon(icon, size: AppIconSize.sm, color: c), const SizedBox(width: AppSpacing.xxs)],
      Text(label, style: TextStyle(color: c, fontSize: AppTextScale.small, fontWeight: FontWeight.w700)),
    ]));
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({required this.status, super.key});
  @override
  Widget build(BuildContext context) {
    return ShadBadge.outline(child: Text(status));
  }
}

class InfoRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  const InfoRow({required this.label, required this.value, super.key, this.icon});
  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs), child: Row(children: [
      if (icon != null) ...[Icon(icon, size: AppIconSize.sm, color: scheme.mutedForeground), const SizedBox(width: AppSpacing.xs)],
      Expanded(child: Text(label, style: tt.muted)),
      Text(value, style: tt.small.copyWith(fontWeight: FontWeight.w600)),
    ]));
  }
}