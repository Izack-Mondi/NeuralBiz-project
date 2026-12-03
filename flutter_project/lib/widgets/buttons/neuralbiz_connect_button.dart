import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../common/neuralbiz_pressable.dart';

enum NeuralBizConnectButtonState { idle, connecting, connected }

class NeuralBizConnectButton extends StatelessWidget {
  const NeuralBizConnectButton({
    super.key,
    required this.state,
    this.onPressed,
    this.fullWidth = false,
    this.height = 48,
  });

  final NeuralBizConnectButtonState state;
  final VoidCallback? onPressed;
  final bool fullWidth;
  final double height;

  String get _label {
    switch (state) {
      case NeuralBizConnectButtonState.idle:
        return 'Connect';
      case NeuralBizConnectButtonState.connecting:
        return 'Connecting...';
      case NeuralBizConnectButtonState.connected:
        return 'Connected';
    }
  }

  bool get _isDisabled =>
      state == NeuralBizConnectButtonState.connected || onPressed == null;

  @override
  Widget build(BuildContext context) {
    final isLoading = state == NeuralBizConnectButtonState.connecting;

    return NeuralBizPressable(
      enabled: !_isDisabled,
      child: AnimatedContainer(
        duration: NeuralBizMotion.duration(context, NeuralBizMotion.fast),
        curve: NeuralBizMotion.curveStandard,
        width: fullWidth ? double.infinity : null,
        height: height,
        constraints: fullWidth ? null : const BoxConstraints(minWidth: 150),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NeuralBizRadius.md),
          color: _isDisabled
              ? NeuralBizColors.backgroundElevated
              : NeuralBizColors.actionBlue,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(NeuralBizRadius.md),
            onTap: _isDisabled ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    else if (state == NeuralBizConnectButtonState.connected)
                      const Icon(Icons.check, size: 18, color: Colors.white)
                    else
                      const Icon(
                        Icons.link_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    if (isLoading ||
                        state == NeuralBizConnectButtonState.connected ||
                        state == NeuralBizConnectButtonState.idle)
                      const SizedBox(width: 8),
                    Text(
                      _label,
                      style: NeuralBizTypography.buttonLabel.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
