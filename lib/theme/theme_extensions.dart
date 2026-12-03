import 'package:flutter/material.dart';
import 'app_colors.dart';

extension KussiyaThemeContext on BuildContext {
  AppColorScheme get colors => Theme.of(this).extension<AppColorScheme>()!;
  TextTheme get text => Theme.of(this).textTheme;
}