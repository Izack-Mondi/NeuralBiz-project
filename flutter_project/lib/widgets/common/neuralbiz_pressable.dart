import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_motion.dart';

class NeuralBizPressable extends StatefulWidget {
  const NeuralBizPressable({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<NeuralBizPressable> createState() => _NeuralBizPressableState();
}

class _NeuralBizPressableState extends State<NeuralBizPressable> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (!widget.enabled || _pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? NeuralBizMotion.pressScale(context) : 1,
        duration: NeuralBizMotion.duration(context, NeuralBizMotion.micro),
        curve: NeuralBizMotion.curveStandard,
        child: widget.child,
      ),
    );
  }
}
