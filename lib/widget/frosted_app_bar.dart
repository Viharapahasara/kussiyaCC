import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

class FrostedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FrostedAppBar({super.key, this.title, this.actions});

  final Widget? title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppBar(
      backgroundColor: c.surface.withValues(alpha: 0.5),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: ColoredBox(color: c.surface.withValues(alpha: 0.7)),
        ),
      ),
      title: title,
      actions: actions,
    );
  }
}