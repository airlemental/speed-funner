import 'package:flutter/material.dart';

class TimerStyle {
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? numberColor;
  final Color? labelColor;

  const TimerStyle({
    this.borderColor,
    this.backgroundColor,
    this.numberColor,
    this.labelColor,
  });

  /// Blends two styles for theme transitions. Returns null only when both are null.
  static TimerStyle? lerp(TimerStyle? a, TimerStyle? b, double t) {
    if (a == null && b == null) return null;
    return TimerStyle(
      borderColor: Color.lerp(a?.borderColor, b?.borderColor, t),
      backgroundColor: Color.lerp(a?.backgroundColor, b?.backgroundColor, t),
      numberColor: Color.lerp(a?.numberColor, b?.numberColor, t),
      labelColor: Color.lerp(a?.labelColor, b?.labelColor, t),
    );
  }
}
