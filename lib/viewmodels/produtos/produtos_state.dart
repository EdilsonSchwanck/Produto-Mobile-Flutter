part of 'produtos_bloc.dart';

enum ProdutosStatus { carregando, sucesso, falha }

final class AvisoProdutos extends Equatable {
  const AvisoProdutos(this.texto, {this.erro = false});

  final String texto;
  final bool erro;

  @override
  List<Object?> get props => [texto, erro];
}

final class ProdutosState extends Equatable {
  const ProdutosState({
    this.status = ProdutosStatus.carregando,
    this.paginaServidor,
    this.todos,
    this.busca = '',
    this.paginaBusca = 0,
    this.excluindo = const {},
    this.erro,
    this.aviso,
  });

  static const itensPorPagina = 10;

  final ProdutosStatus status;
  final PaginaProdutos? paginaServidor;
  final List<Produto>? todos;
  final String busca;
  final int paginaBusca;
  final Set<int> excluindo;
  final String? erro;
  final AvisoProdutos? aviso;

  bool get emBusca => Texto.normalizar(busca).isNotEmpty;

  bool get carregando => status == ProdutosStatus.carregando;

  bool get aguardandoDados => emBusca ? todos == null : paginaServidor == null;

  bool get vazio => !emBusca && paginaServidor?.totalItens == 0;

  bool get semResultado => emBusca && todos != null && filtrados.isEmpty;

  int? get totalCadastrados => paginaServidor?.totalItens ?? todos?.length;

  List<Produto> get filtrados {
    final termo = Texto.normalizar(busca);
    final lista = todos ?? const <Produto>[];
    if (termo.isEmpty) return lista;
    return lista
        .where((produto) => Texto.normalizar(produto.descricao).contains(termo))
        .toList();
  }

  int get totalItens =>
      emBusca ? filtrados.length : paginaServidor?.totalItens ?? 0;

  int get tamanhoPagina => emBusca
      ? itensPorPagina
      : paginaServidor?.tamanhoPagina ?? itensPorPagina;

  int get totalPaginas {
    if (!emBusca) return max(1, paginaServidor?.totalPaginas ?? 1);
    final total = filtrados.length;
    return total == 0 ? 1 : (total + itensPorPagina - 1) ~/ itensPorPagina;
  }

  int get paginaAtual => emBusca
      ? paginaBusca.clamp(0, totalPaginas - 1)
      : max(0, (paginaServidor?.pagina ?? 1) - 1);

  List<Produto> get itensDaPagina => emBusca
      ? filtrados
            .skip(paginaAtual * itensPorPagina)
            .take(itensPorPagina)
            .toList()
      : paginaServidor?.itens ?? const [];

  ProdutosState copyWith({
    ProdutosStatus? status,
    PaginaProdutos? paginaServidor,
    List<Produto>? todos,
    bool limparTodos = false,
    String? busca,
    int? paginaBusca,
    Set<int>? excluindo,
    String? erro,
    AvisoProdutos? aviso,
  }) => ProdutosState(
    status: status ?? this.status,
    paginaServidor: paginaServidor ?? this.paginaServidor,
    todos: limparTodos ? null : todos ?? this.todos,
    busca: busca ?? this.busca,
    paginaBusca: paginaBusca ?? this.paginaBusca,
    excluindo: excluindo ?? this.excluindo,
    erro: erro,
    aviso: aviso,
  );

  @override
  List<Object?> get props => [
    status,
    paginaServidor,
    todos,
    busca,
    paginaBusca,
    excluindo,
    erro,
    aviso,
  ];
}
