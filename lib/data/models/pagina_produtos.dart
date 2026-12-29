import 'package:equatable/equatable.dart';

import 'produto.dart';

class PaginaProdutos extends Equatable {
  const PaginaProdutos({
    required this.itens,
    required this.pagina,
    required this.tamanhoPagina,
    required this.totalItens,
    required this.totalPaginas,
  });

  factory PaginaProdutos.fromJson(Map<String, dynamic> json) {
    final tamanhoPagina = json['tamanhoPagina'] as int? ?? 10;
    final totalItens = json['totalItens'] as int? ?? 0;
    return PaginaProdutos(
      itens: (json['itens'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(Produto.fromJson)
          .where((produto) => produto.ativo)
          .toList(),
      pagina: json['pagina'] as int? ?? 1,
      tamanhoPagina: tamanhoPagina,
      totalItens: totalItens,
      totalPaginas:
          json['totalPaginas'] as int? ??
          (tamanhoPagina <= 0 ? 0 : (totalItens / tamanhoPagina).ceil()),
    );
  }

  final List<Produto> itens;
  final int pagina;
  final int tamanhoPagina;
  final int totalItens;
  final int totalPaginas;

  bool get temProxima => pagina < totalPaginas;

  PaginaProdutos semProduto(int id) {
    final restantes = itens.where((produto) => produto.id != id).toList();
    return PaginaProdutos(
      itens: restantes,
      pagina: pagina,
      tamanhoPagina: tamanhoPagina,
      totalItens: totalItens - (itens.length - restantes.length),
      totalPaginas: totalPaginas,
    );
  }

  @override
  List<Object?> get props => [
    itens,
    pagina,
    tamanhoPagina,
    totalItens,
    totalPaginas,
  ];
}
