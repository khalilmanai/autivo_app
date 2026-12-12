import 'dart:async';

import 'package:flutter/widgets.dart';

class StaggeredAnimation extends StatefulWidget {
  const StaggeredAnimation({
    required this.child,
    this.index = 0,
    super.key,
    this.baseDelay = const Duration(milliseconds: 90),
    this.animationDuration = const Duration(milliseconds: 320),
    this.curve = Curves.easeOutCubic,
    this.offset = const Offset(0, 0.14),
    this.beginScale = 0.92,
  });

  final Widget child;
  final int index;
  final Duration baseDelay;
  final Duration animationDuration;
  final Curve curve;
  final Offset offset;
  final double beginScale;

  @override
  State<StaggeredAnimation> createState() => _StaggeredAnimationState();
}

class _StaggeredAnimationState extends State<StaggeredAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.animationDuration);
    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);
    _fade = curved;
    _slide = Tween(begin: widget.offset, end: Offset.zero).animate(curved);
    _scale = Tween<double>(begin: widget.beginScale, end: 1).animate(curved);
    _timer = Timer(widget.baseDelay * (widget.index + 1), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}