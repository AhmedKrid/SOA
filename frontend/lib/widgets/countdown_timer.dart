import 'package:flutter/material.dart';
import '../utils/date_formatter.dart';

class CountdownTimer extends StatelessWidget {
  final int seconds;
  final double? fontSize;
  final Color? color;

  const CountdownTimer({
    super.key,
    required this.seconds,
    this.fontSize,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      DateFormatter.formatCountdown(seconds),
      style: TextStyle(
        fontSize: fontSize ?? 48,
        fontWeight: FontWeight.bold,
        color: color ?? Colors.white,
      ),
    );
  }
}
