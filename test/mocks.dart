import 'dart:math';

import 'package:mocktail/mocktail.dart';
import 'package:produto/core/network/api_client.dart';
import 'package:produto/core/session/sessao_service.dart';
import 'package:produto/core/session/token_storage.dart';
import 'package:produto/data/models/pagina_produtos.dart';
import 'package:produto/data/models/produto.dart';
import 'package:produto/data/models/token_acesso.dart';
import 'package:produto/data/repositories/auth_repository.dart';
import 'package:produto/data/repositories/produto_repository.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockSessaoService extends Mock implements SessaoService {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProdutoRepository extends Mock implements ProdutoRepository {}

class TokenStorageEmMemoria implements TokenStorage {
  TokenStorageEmMemoria([this.token]);

  TokenAcesso? token;

  @override
  Future<TokenAcesso?> ler() async => token;

  @override
  Future<void> salvar(TokenAcesso token) async => this.token = token;

  @override
  Future<void> remover() async => token = null;
}

TokenAcesso tokenValido() => TokenAcesso(
  token: 'jwt',
  expiraEm: DateTime.now().add(const Duration(hours: 1)),
);

TokenAcesso tokenExpirado() => TokenAcesso(
  token: 'jwt',
  expiraEm: DateTime.now().subtract(const Duration(hours: 1)),
);

List<Produto> simularServidor(
  MockProdutoRepository repositorio,
  List<Produto> produtos, {
  int tamanhoMaximo = 50,
}) {
  final banco = [...produtos];
  when(
    () => repositorio.listar(
      pagina: any(named: 'pagina'),
      tamanhoPagina: any(named: 'tamanhoPagina'),
    ),
  ).thenAnswer((chamada) async {
    final pagina = max(1, chamada.namedArguments[#pagina] as int);
    final tamanho = (chamada.namedArguments[#tamanhoPagina] as int).clamp(
      1,
      tamanhoMaximo,
    );
    return PaginaProdutos(
      itens: banco.skip((pagina - 1) * tamanho).take(tamanho).toList(),
      pagina: pagina,
      tamanhoPagina: tamanho,
      totalItens: banco.length,
      totalPaginas: (banco.length / tamanho).ceil(),
    );
  });
  when(repositorio.listarTodos).thenAnswer((_) async => [...banco]);
  when(() => repositorio.excluir(any())).thenAnswer(
    (chamada) async =>
        banco.removeWhere((p) => p.id == chamada.positionalArguments.first),
  );
  return banco;
}

List<Produto> gerarProdutos(int quantidade, {String nome = 'Item'}) => [
  for (var i = 1; i <= quantidade; i++)
    Produto(id: i, descricao: '$nome $i', preco: i.toDouble(), estoque: i % 3),
];
