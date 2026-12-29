import 'dart:math';

import 'package:flutter/material.dart';

class Paginacao extends StatelessWidget {
  const Paginacao({
    required this.paginaAtual,
    required this.totalPaginas,
    required this.totalItens,
    required this.itensPorPagina,
    required this.aoSelecionar,
    super.key,
  });

  final int paginaAtual;
  final int totalPaginas;
  final int totalItens;
  final int itensPorPagina;
  final ValueChanged<int> aoSelecionar;

  static List<int?> paginasVisiveis(int atual, int total) {
    final paginas = {
      0,
      total - 1,
      for (var i = atual - 1; i <= atual + 1; i++)
        if (i >= 0 && i < total) i,
    }.toList()..sort();
    final resultado = <int?>[];
    for (final pagina in paginas) {
      if (resultado.isNotEmpty && pagina - resultado.last! > 1) {
        resultado.add(pagina - resultado.last! == 2 ? pagina - 1 : null);
      }
      resultado.add(pagina);
    }
    return resultado.whereType<int?>().toList();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final inicio = paginaAtual * itensPorPagina + 1;
    final fim = min((paginaAtual + 1) * itensPorPagina, totalItens);
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Seta(
                icone: Icons.chevron_left_rounded,
                dica: 'Página anterior',
                aoTocar: paginaAtual > 0
                    ? () => aoSelecionar(paginaAtual - 1)
                    : null,
              ),
              const SizedBox(width: 4),
              for (final pagina in paginasVisiveis(paginaAtual, totalPaginas))
                pagina == null
                    ? SizedBox(
                        width: 28,
                        child: Text(
                          '…',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.titleMedium,
                        ),
                      )
                    : _NumeroPagina(
                        pagina: pagina,
                        selecionada: pagina == paginaAtual,
                        aoTocar: () => aoSelecionar(pagina),
                      ),
              const SizedBox(width: 4),
              _Seta(
                icone: Icons.chevron_right_rounded,
                dica: 'Próxima página',
                aoTocar: paginaAtual < totalPaginas - 1
                    ? () => aoSelecionar(paginaAtual + 1)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Mostrando $inicio a $fim de $totalItens',
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Seta extends StatelessWidget {
  const _Seta({required this.icone, required this.dica, this.aoTocar});

  final IconData icone;
  final String dica;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: dica,
      onPressed: aoTocar,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icone),
    );
  }
}

class _NumeroPagina extends StatelessWidget {
  const _NumeroPagina({
    required this.pagina,
    required this.selecionada,
    required this.aoTocar,
  });

  final int pagina;
  final bool selecionada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        selected: selecionada,
        button: true,
        label: 'Página ${pagina + 1}',
        excludeSemantics: true,
        child: Material(
          color: selecionada ? cores.primary : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: selecionada ? null : aoTocar,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Text(
                  '${pagina + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selecionada ? cores.onPrimary : cores.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
