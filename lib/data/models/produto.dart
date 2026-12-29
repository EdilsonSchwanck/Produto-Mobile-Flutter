import 'package:equatable/equatable.dart';

class Produto extends Equatable {
  const Produto({
    required this.id,
    required this.descricao,
    required this.preco,
    required this.estoque,
    this.ativo = true,
  });

  factory Produto.fromJson(Map<String, dynamic> json) => Produto(
    id: json['id'] as int,
    descricao: json['descricao'] as String? ?? '',
    preco: (json['preco'] as num).toDouble(),
    estoque: json['estoque'] as int,
    ativo: json['ativo'] as bool? ?? true,
  );

  final int id;
  final String descricao;
  final double preco;
  final int estoque;
  final bool ativo;

  @override
  List<Object?> get props => [id, descricao, preco, estoque, ativo];
}
