import 'package:flutter/material.dart';

import '../../core/formatters/moeda.dart';
import '../../data/models/produto.dart';

class ProdutoCard extends StatelessWidget {
  const ProdutoCard({
    required this.produto,
    required this.excluindo,
    required this.aoEditar,
    required this.aoExcluir,
    super.key,
  });

  final Produto produto;
  final bool excluindo;
  final VoidCallback aoEditar;
  final VoidCallback aoExcluir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return AnimatedOpacity(
      opacity: excluindo ? 0.5 : 1,
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: tema.brightness == Brightness.light
            ? cores.surfaceContainerLowest
            : cores.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cores.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: InkWell(
          onTap: excluindo ? null : aoEditar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
            child: Row(
              children: [
                _Inicial(descricao: produto.descricao),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        produto.descricao,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            Moeda.formatar(produto.preco),
                            style: tema.textTheme.titleMedium?.copyWith(
                              color: cores.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          _Estoque(quantidade: produto.estoque),
                        ],
                      ),
                    ],
                  ),
                ),
                if (excluindo)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  )
                else
                  IconButton(
                    tooltip: 'Excluir',
                    color: cores.onSurfaceVariant,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: aoExcluir,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Inicial extends StatelessWidget {
  const _Inicial({required this.descricao});

  final String descricao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final texto = descricao.trim();
    return ExcludeSemantics(
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tema.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          texto.isEmpty ? '?' : texto.characters.first.toUpperCase(),
          style: tema.textTheme.titleLarge?.copyWith(
            color: tema.colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _Estoque extends StatelessWidget {
  const _Estoque({required this.quantidade});

  final int quantidade;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final vazio = quantidade == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: vazio ? cores.errorContainer : cores.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        vazio ? 'Sem estoque' : 'Estoque: $quantidade',
        style: tema.textTheme.labelMedium?.copyWith(
          color: vazio ? cores.onErrorContainer : cores.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
