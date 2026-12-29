import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class LogoMarca extends StatelessWidget {
  const LogoMarca({this.tamanho = 64, super.key});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: AppTheme.corDestaque,
        borderRadius: BorderRadius.circular(tamanho * 0.3),
      ),
      child: Icon(
        Icons.inventory_2_rounded,
        size: tamanho * 0.54,
        color: AppTheme.corSobreDestaque,
      ),
    );
  }
}
