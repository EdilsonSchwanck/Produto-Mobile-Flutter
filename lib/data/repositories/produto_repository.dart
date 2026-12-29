import '../../core/network/api_client.dart';
import '../models/dados_produto.dart';
import '../models/pagina_produtos.dart';
import '../models/produto.dart';

abstract interface class ProdutoRepository {
  Future<PaginaProdutos> listar({int pagina = 1, int tamanhoPagina = 10});

  Future<List<Produto>> listarTodos();

  Future<Produto> obter(int id);

  Future<void> criar(DadosProduto dados);

  Future<void> atualizar(int id, DadosProduto dados);

  Future<void> excluir(int id);
}

class ProdutoRepositoryImpl implements ProdutoRepository {
  const ProdutoRepositoryImpl(this._api);

  static const _caminho = '/api/produtos';
  static const _tamanhoLote = 50;

  final ApiClient _api;

  @override
  Future<PaginaProdutos> listar({
    int pagina = 1,
    int tamanhoPagina = 10,
  }) async {
    final dados = await _api.get(
      '$_caminho?pagina=$pagina&tamanhoPagina=$tamanhoPagina',
    );
    return PaginaProdutos.fromJson(dados as Map<String, dynamic>);
  }

  @override
  Future<List<Produto>> listarTodos() async {
    final produtos = <Produto>[];
    var numero = 1;
    while (true) {
      final pagina = await listar(pagina: numero, tamanhoPagina: _tamanhoLote);
      produtos.addAll(pagina.itens);
      if (!pagina.temProxima || pagina.pagina < numero) return produtos;
      numero = pagina.pagina + 1;
    }
  }

  @override
  Future<Produto> obter(int id) async {
    final dados = await _api.get('$_caminho/$id');
    return Produto.fromJson(dados as Map<String, dynamic>);
  }

  @override
  Future<void> criar(DadosProduto dados) async {
    await _api.post(_caminho, dados.toJson());
  }

  @override
  Future<void> atualizar(int id, DadosProduto dados) async {
    await _api.put('$_caminho/$id', dados.toJson());
  }

  @override
  Future<void> excluir(int id) async {
    await _api.delete('$_caminho/$id');
  }
}
