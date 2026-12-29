import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/produtos/produtos_bloc.dart';
import 'campo_busca.dart';

class ProdutosCabecalho extends StatelessWidget {
  const ProdutosCabecalho({
    required this.aoBuscar,
    required this.aoSair,
    required this.saindo,
    super.key,
  });

  final ValueChanged<String> aoBuscar;
  final VoidCallback aoSair;
  final bool saindo;

  String _resumo(ProdutosState state) {
    if (state.status == ProdutosStatus.falha) return 'Lista indisponível';
    final total = state.totalCadastrados;
    if (total == null) return 'Carregando...';
    if (total == 0) return 'Nenhum item';
    return total == 1 ? '1 item' : '$total itens';
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.barraSobreMarca,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppTheme.corMarca,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Produtos',
                            style: textos.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          BlocBuilder<ProdutosBloc, ProdutosState>(
                            builder: (_, state) => Text(
                              _resumo(state),
                              style: textos.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sair',
                      onPressed: saindo ? null : aoSair,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.white.withValues(
                          alpha: 0.12,
                        ),
                        minimumSize: const Size.square(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: saindo
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.logout_rounded, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CampoBusca(aoAlterar: aoBuscar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
