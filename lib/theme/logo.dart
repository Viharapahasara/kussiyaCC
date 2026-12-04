import 'package:flutter/material.dart';
import 'package:kussiya/theme/app_typography.dart';
import 'package:kussiya/theme/theme_extensions.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(' l=iaish',
      style: AppTextStyles.customTitle.copyWith(color: context.colors.onSurface),
      ),
    );
     

    
  }
}

class Logo2 extends StatelessWidget {
  const Logo2({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(' l=iaish',
      style: AppTextStyles.customTitle2.copyWith(color: context.colors.onSurface),
      ),
    );
     

    
  }
}