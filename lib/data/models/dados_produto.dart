import 'package:equatable/equatable.dart';

class DadosProduto extends Equatable {
  const DadosProduto({
    required this.descricao,
    required this.preco,
    required this.estoque,
  });

  final String descricao;
  final double preco;
  final int estoque;

  Map<String, dynamic> toJson() => {
    'descricao': descricao,
    'preco': preco,
    'estoque': estoque,
  };

  @override
  List<Object?> get props => [descricao, preco, estoque];
}
