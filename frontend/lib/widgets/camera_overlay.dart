import 'package:flutter/material.dart';
import 'countdown_timer.dart';

class CameraOverlay extends StatelessWidget {
  final int? countdownSeconds;
  final bool showCountdown;
  final Widget? child;

  const CameraOverlay({
    super.key,
    this.countdownSeconds,
    this.showCountdown = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (child != null) child!,
        if (showCountdown && countdownSeconds != null && countdownSeconds! > 0)
          Container(
            color: Colors.black54,
            child: Center(
              child: CountdownTimer(
                seconds: countdownSeconds!,
                fontSize: 72,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

