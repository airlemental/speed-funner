import 'package:flutter/material.dart';
import 'package:speed_funner/screens/timer_style.dart';

class TimerTheme extends ThemeExtension<TimerTheme> {
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? numberColor;
  final Color? labelColor;
  final TimerStyle? normal;
  final TimerStyle? caution;
  final TimerStyle? warning;

  const TimerTheme({
    this.borderColor,
    this.backgroundColor,
    this.numberColor,
    this.labelColor,
    this.normal,
    this.caution,
    this.warning,
  });

  @override
  ThemeExtension<TimerTheme> copyWith({
    Color? borderColor,
    Color? backgroundColor,
    Color? numberColor,
    Color? labelColor,
    TimerStyle? normal,
    TimerStyle? caution,
    TimerStyle? warning,
  }) {
    return TimerTheme(
      borderColor: borderColor ?? this.borderColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      numberColor: numberColor ?? this.numberColor,
      labelColor: labelColor ?? this.labelColor,
      normal: normal ?? this.normal,
      caution: caution ?? this.caution,
      warning: warning ?? this.warning,
    );
  }

  @override
  ThemeExtension<TimerTheme> lerp(
      ThemeExtension<TimerTheme>? other,
      double t,
      ) {
    if (other is! TimerTheme) {
      return this;
    }
    return TimerTheme(
      borderColor: Color.lerp(borderColor, other.borderColor, t),
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      numberColor: Color.lerp(numberColor, other.numberColor, t),
      labelColor: Color.lerp(labelColor, other.labelColor, t),
      normal: TimerStyle.lerp(normal, other.normal, t),
      caution: TimerStyle.lerp(caution, other.caution, t),
      warning: TimerStyle.lerp(warning, other.warning, t),
    );
  }
}
