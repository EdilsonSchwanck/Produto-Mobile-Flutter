import 'package:flutter/material.dart';

class MensagemCentral extends StatelessWidget {
  const MensagemCentral({
    required this.icone,
    required this.titulo,
    this.textoAcao,
    this.aoAcionar,
    super.key,
  });

  final IconData icone;
  final String titulo;
  final String? textoAcao;
  final VoidCallback? aoAcionar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: tema.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icone, size: 44, color: tema.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            if (textoAcao != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: aoAcionar, child: Text(textoAcao!)),
            ],
          ],
        ),
      ),
    );
  }
}
