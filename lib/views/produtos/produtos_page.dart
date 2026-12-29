import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/produto.dart';
import '../../data/repositories/produto_repository.dart';
import '../../viewmodels/produtos/produtos_bloc.dart';
import '../../viewmodels/sessao/sessao_bloc.dart';
import '../widgets/avisos.dart';
import '../widgets/mensagem_central.dart';
import 'paginacao.dart';
import 'produto_card.dart';
import 'produto_form_page.dart';
import 'produtos_cabecalho.dart';

class ProdutosPage extends StatelessWidget {
  const ProdutosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProdutosBloc(context.read<ProdutoRepository>())
            ..add(const ProdutosCarregados()),
      child: const _ProdutosView(),
    );
  }
}

class _ProdutosView extends StatelessWidget {
  const _ProdutosView();

  Future<void> _abrirFormulario(BuildContext context, {int? id}) async {
    final bloc = context.read<ProdutosBloc>();
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProdutoFormPage(produtoId: id)),
    );
    if (salvo != true || bloc.isClosed) return;
    bloc.add(const ProdutosCarregados());
    if (context.mounted) mostrarAviso(context, 'Produto salvo.');
  }

  Future<void> _confirmarExclusao(BuildContext context, Produto produto) async {
    final bloc = context.read<ProdutosBloc>();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir produto?'),
        content: Text('"${produto.descricao}" deixará de aparecer na lista.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Excluir',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmado == true && !bloc.isClosed) {
      bloc.add(ProdutoExcluido(produto.id));
    }
  }

  Future<void> _atualizar(BuildContext context) async {
    final bloc = context.read<ProdutosBloc>()..add(const ProdutosCarregados());
    await bloc.stream.firstWhere(
      (state) => state.status != ProdutosStatus.carregando,
      orElse: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo produto'),
      ),
      body: Column(
        children: [
          ProdutosCabecalho(
            saindo: context.select((SessaoBloc bloc) => bloc.state.saindo),
            aoBuscar: (texto) =>
                context.read<ProdutosBloc>().add(ProdutosBuscaAlterada(texto)),
            aoSair: () =>
                context.read<SessaoBloc>().add(const SessaoSaidaSolicitada()),
          ),
          Expanded(
            child: BlocConsumer<ProdutosBloc, ProdutosState>(
              listenWhen: (anterior, atual) =>
                  atual.aviso != null && anterior.aviso != atual.aviso,
              listener: (context, state) => mostrarAviso(
                context,
                state.aviso!.texto,
                erro: state.aviso!.erro,
              ),
              builder: _construirConteudo,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirConteudo(BuildContext context, ProdutosState state) {
    if (state.status == ProdutosStatus.falha) {
      return MensagemCentral(
        icone: Icons.cloud_off_outlined,
        titulo: state.erro ?? 'Não foi possível carregar os produtos.',
        textoAcao: 'Tentar novamente',
        aoAcionar: () =>
            context.read<ProdutosBloc>().add(const ProdutosCarregados()),
      );
    }

    if (state.aguardandoDados) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.vazio) {
      return MensagemCentral(
        icone: Icons.inventory_2_outlined,
        titulo: 'Nenhum produto cadastrado.',
        textoAcao: 'Atualizar',
        aoAcionar: () =>
            context.read<ProdutosBloc>().add(const ProdutosCarregados()),
      );
    }

    if (state.semResultado) {
      return MensagemCentral(
        icone: Icons.search_off,
        titulo: 'Nenhum produto encontrado para "${state.busca.trim()}".',
      );
    }

    final lista = RefreshIndicator(
      onRefresh: () => _atualizar(context),
      child: ListView(
        key: PageStorageKey('pagina-${state.paginaAtual}'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: [
          for (final produto in state.itensDaPagina)
            Padding(
              key: ValueKey(produto.id),
              padding: const EdgeInsets.only(bottom: 12),
              child: ProdutoCard(
                produto: produto,
                excluindo: state.excluindo.contains(produto.id),
                aoEditar: () => _abrirFormulario(context, id: produto.id),
                aoExcluir: () => _confirmarExclusao(context, produto),
              ),
            ),
          if (state.totalPaginas > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Paginacao(
                paginaAtual: state.paginaAtual,
                totalPaginas: state.totalPaginas,
                totalItens: state.totalItens,
                itensPorPagina: state.tamanhoPagina,
                aoSelecionar: (pagina) => context.read<ProdutosBloc>().add(
                  ProdutosPaginaAlterada(pagina),
                ),
              ),
            ),
        ],
      ),
    );

    return Stack(
      children: [
        lista,
        if (state.carregando)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 3),
          ),
      ],
    );
  }
}
