part of 'produto_form_bloc.dart';

sealed class ProdutoFormEvent extends Equatable {
  const ProdutoFormEvent();

  @override
  List<Object?> get props => [];
}

final class ProdutoFormIniciado extends ProdutoFormEvent {
  const ProdutoFormIniciado();
}

final class ProdutoFormEnviado extends ProdutoFormEvent {
  const ProdutoFormEnviado(this.dados);

  final DadosProduto dados;

  @override
  List<Object?> get props => [dados];
}
