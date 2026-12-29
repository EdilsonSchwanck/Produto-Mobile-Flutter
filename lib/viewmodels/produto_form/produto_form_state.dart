part of 'produto_form_bloc.dart';

enum ProdutoFormStatus {
  carregando,
  falhaAoCarregar,
  pronto,
  salvando,
  salvo,
  falhaAoSalvar,
}

final class ProdutoFormState extends Equatable {
  const ProdutoFormState({required this.status, this.produto, this.erro});

  final ProdutoFormStatus status;
  final Produto? produto;
  final String? erro;

  ProdutoFormState copyWith({
    ProdutoFormStatus? status,
    Produto? produto,
    String? erro,
  }) => ProdutoFormState(
    status: status ?? this.status,
    produto: produto ?? this.produto,
    erro: erro,
  );

  @override
  List<Object?> get props => [status, produto, erro];
}
