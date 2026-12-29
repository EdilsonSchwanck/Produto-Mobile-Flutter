import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:produto/core/error/api_exception.dart';
import 'package:produto/core/session/sessao_service.dart';
import 'package:produto/data/repositories/auth_repository.dart';
import 'package:produto/data/repositories/produto_repository.dart';

import '../mocks.dart';

void main() {
  late MockApiClient api;

  setUp(() => api = MockApiClient());

  test('login guarda o token recebido', () async {
    final storage = TokenStorageEmMemoria();
    when(
      () => api.post('/api/auth/login', any(), autenticada: false),
    ).thenAnswer(
      (_) async => {'token': 'abc', 'expiraEm': '2099-01-01T00:00:00Z'},
    );

    await AuthRepositoryImpl(
      api: api,
      sessao: SessaoServiceImpl(storage),
    ).entrar(email: 'a@b.com', senha: '123456');

    expect(storage.token?.token, 'abc');
  });

  for (final falha in [null, const ApiException('Erro', statusCode: 500)]) {
    test(
      'logout apaga o token ${falha == null ? 'com sucesso' : 'com falha'} na API',
      () async {
        final storage = TokenStorageEmMemoria(tokenValido());
        final sessao = SessaoServiceImpl(storage);
        Future<Object?> chamada() =>
            api.post('/api/auth/logout', any(), encerrarSessaoSe401: false);
        when(chamada).thenAnswer((_) async {
          expect(storage.token, isNotNull);
          if (falha != null) throw falha;
          return null;
        });

        await AuthRepositoryImpl(api: api, sessao: sessao).sair();

        verify(chamada).called(1);
        expect(storage.token, isNull);
      },
    );
  }

  Map<String, dynamic> produtoJson(int id, {bool ativo = true}) => {
    'id': id,
    'descricao': 'Produto $id',
    'preco': 1.5,
    'estoque': 1,
    'ativo': ativo,
  };

  test('lê a página do servidor e ignora inativos', () async {
    when(() => api.get('/api/produtos?pagina=2&tamanhoPagina=10')).thenAnswer(
      (_) async => {
        'itens': [produtoJson(11), produtoJson(12, ativo: false)],
        'pagina': 2,
        'tamanhoPagina': 10,
        'totalItens': 12,
        'totalPaginas': 2,
        'temProxima': false,
        'temAnterior': true,
      },
    );

    final pagina = await ProdutoRepositoryImpl(
      api,
    ).listar(pagina: 2, tamanhoPagina: 10);

    expect(pagina.itens.map((p) => p.id), [11]);
    expect(pagina.pagina, 2);
    expect(pagina.totalItens, 12);
    expect(pagina.totalPaginas, 2);
    expect(pagina.temProxima, isFalse);
  });

  test('listarTodos percorre todas as páginas', () async {
    for (final numero in [1, 2, 3]) {
      when(
        () => api.get('/api/produtos?pagina=$numero&tamanhoPagina=50'),
      ).thenAnswer(
        (_) async => {
          'itens': [
            for (var i = 1; i <= (numero == 3 ? 10 : 50); i++)
              produtoJson((numero - 1) * 50 + i),
          ],
          'pagina': numero,
          'tamanhoPagina': 50,
          'totalItens': 110,
          'totalPaginas': 3,
        },
      );
    }

    final produtos = await ProdutoRepositoryImpl(api).listarTodos();

    expect(produtos.length, 110);
    expect(produtos.last.id, 110);
    verifyNever(() => api.get('/api/produtos?pagina=4&tamanhoPagina=50'));
  });
}
