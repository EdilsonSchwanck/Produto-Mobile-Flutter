import 'package:flutter/material.dart';

class BotaoCarregando extends StatelessWidget {
  const BotaoCarregando({
    required this.texto,
    required this.carregando,
    required this.aoPressionar,
    super.key,
  });

  final String texto;
  final bool carregando;
  final VoidCallback aoPressionar;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: carregando ? null : aoPressionar,
      child: carregando
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : Text(texto),
    );
  }
}
