import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/api_exception.dart';
import '../../data/models/dados_produto.dart';
import '../../data/models/produto.dart';
import '../../data/repositories/produto_repository.dart';

part 'produto_form_event.dart';
part 'produto_form_state.dart';

class ProdutoFormBloc extends Bloc<ProdutoFormEvent, ProdutoFormState> {
  ProdutoFormBloc(this._repositorio, {this.produtoId})
    : super(
        ProdutoFormState(
          status: produtoId == null
              ? ProdutoFormStatus.pronto
              : ProdutoFormStatus.carregando,
        ),
      ) {
    on<ProdutoFormIniciado>(_aoIniciar);
    on<ProdutoFormEnviado>(_aoEnviar);
  }

  final ProdutoRepository _repositorio;
  final int? produtoId;

  Future<void> _aoIniciar(
    ProdutoFormIniciado event,
    Emitter<ProdutoFormState> emit,
  ) async {
    final id = produtoId;
    if (id == null) return;
    emit(state.copyWith(status: ProdutoFormStatus.carregando));
    try {
      final produto = await _repositorio.obter(id);
      emit(state.copyWith(status: ProdutoFormStatus.pronto, produto: produto));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: ProdutoFormStatus.falhaAoCarregar,
          erro: e.mensagem,
        ),
      );
    }
  }

  Future<void> _aoEnviar(
    ProdutoFormEnviado event,
    Emitter<ProdutoFormState> emit,
  ) async {
    emit(state.copyWith(status: ProdutoFormStatus.salvando));
    try {
      final id = produtoId;
      if (id == null) {
        await _repositorio.criar(event.dados);
      } else {
        await _repositorio.atualizar(id, event.dados);
      }
      emit(state.copyWith(status: ProdutoFormStatus.salvo));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: ProdutoFormStatus.falhaAoSalvar,
          erro: e.mensagem,
        ),
      );
    }
  }
}
