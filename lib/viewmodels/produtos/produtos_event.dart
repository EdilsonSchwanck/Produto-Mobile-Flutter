part of 'produtos_bloc.dart';

sealed class ProdutosEvent extends Equatable {
  const ProdutosEvent();

  @override
  List<Object?> get props => [];
}

final class ProdutosCarregados extends ProdutosEvent {
  const ProdutosCarregados();
}

final class ProdutosBuscaAlterada extends ProdutosEvent {
  const ProdutosBuscaAlterada(this.busca);

  final String busca;

  @override
  List<Object?> get props => [busca];
}

final class ProdutosPaginaAlterada extends ProdutosEvent {
  const ProdutosPaginaAlterada(this.pagina);

  final int pagina;

  @override
  List<Object?> get props => [pagina];
}

final class ProdutoExcluido extends ProdutosEvent {
  const ProdutoExcluido(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
