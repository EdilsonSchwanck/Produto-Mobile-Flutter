import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/api_exception.dart';
import '../../core/formatters/texto.dart';
import '../../data/models/pagina_produtos.dart';
import '../../data/models/produto.dart';
import '../../data/repositories/produto_repository.dart';

part 'produtos_event.dart';
part 'produtos_state.dart';

class ProdutosBloc extends Bloc<ProdutosEvent, ProdutosState> {
  ProdutosBloc(this._repositorio) : super(const ProdutosState()) {
    on<ProdutosCarregados>(_aoCarregar);
    on<ProdutosBuscaAlterada>(_aoBuscar);
    on<ProdutosPaginaAlterada>(_aoPaginar);
    on<ProdutoExcluido>(_aoExcluir);
  }

  final ProdutoRepository _repositorio;
  int _versaoPagina = 0;
  int _versaoTodos = 0;
  bool _carregandoTodos = false;

  Future<void> _aoCarregar(
    ProdutosCarregados event,
    Emitter<ProdutosState> emit,
  ) async {
    if (!state.emBusca) emit(state.copyWith(limparTodos: true));
    await _carregarPagina(state.paginaServidor?.pagina ?? 1, emit);
    if (state.emBusca) await _carregarTodos(emit);
  }

  Future<void> _aoBuscar(
    ProdutosBuscaAlterada event,
    Emitter<ProdutosState> emit,
  ) async {
    emit(state.copyWith(busca: event.busca, paginaBusca: 0, erro: state.erro));
    if (state.emBusca && state.todos == null && !_carregandoTodos) {
      await _carregarTodos(emit);
    } else if (!state.emBusca && state.paginaServidor == null) {
      await _carregarPagina(1, emit);
    }
  }

  Future<void> _aoPaginar(
    ProdutosPaginaAlterada event,
    Emitter<ProdutosState> emit,
  ) async {
    final pagina = event.pagina.clamp(0, state.totalPaginas - 1);
    if (pagina == state.paginaAtual) return;
    if (state.emBusca) {
      emit(state.copyWith(paginaBusca: pagina, erro: state.erro));
    } else {
      await _carregarPagina(pagina + 1, emit);
    }
  }

  Future<void> _aoExcluir(
    ProdutoExcluido event,
    Emitter<ProdutosState> emit,
  ) async {
    if (state.excluindo.contains(event.id)) return;
    emit(state.copyWith(excluindo: {...state.excluindo, event.id}));
    try {
      await _repositorio.excluir(event.id);
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          excluindo: {...state.excluindo}..remove(event.id),
          aviso: AvisoProdutos(e.mensagem, erro: true),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        paginaServidor: state.paginaServidor?.semProduto(event.id),
        todos: state.todos?.where((p) => p.id != event.id).toList(),
        excluindo: {...state.excluindo}..remove(event.id),
        aviso: const AvisoProdutos('Produto excluído.'),
      ),
    );
    await _carregarPagina(state.paginaServidor?.pagina ?? 1, emit);
  }

  Future<void> _carregarPagina(int numero, Emitter<ProdutosState> emit) async {
    final versao = ++_versaoPagina;
    emit(state.copyWith(status: ProdutosStatus.carregando));
    try {
      var pagina = await _repositorio.listar(
        pagina: numero,
        tamanhoPagina: ProdutosState.itensPorPagina,
      );
      if (pagina.itens.isEmpty &&
          pagina.pagina > 1 &&
          pagina.totalPaginas < pagina.pagina) {
        pagina = await _repositorio.listar(
          pagina: max(1, pagina.totalPaginas),
          tamanhoPagina: ProdutosState.itensPorPagina,
        );
      }
      if (versao != _versaoPagina) return;
      emit(
        state.copyWith(
          status: _carregandoTodos
              ? ProdutosStatus.carregando
              : ProdutosStatus.sucesso,
          paginaServidor: pagina,
        ),
      );
    } on ApiException catch (e) {
      if (versao != _versaoPagina) return;
      emit(state.copyWith(status: ProdutosStatus.falha, erro: e.mensagem));
    }
  }

  Future<void> _carregarTodos(Emitter<ProdutosState> emit) async {
    final versao = ++_versaoTodos;
    _carregandoTodos = true;
    emit(state.copyWith(status: ProdutosStatus.carregando));
    try {
      final todos = await _repositorio.listarTodos();
      if (versao != _versaoTodos) return;
      emit(state.copyWith(status: ProdutosStatus.sucesso, todos: todos));
    } on ApiException catch (e) {
      if (versao != _versaoTodos) return;
      emit(state.copyWith(status: ProdutosStatus.falha, erro: e.mensagem));
    } finally {
      if (versao == _versaoTodos) _carregandoTodos = false;
    }
  }
}
