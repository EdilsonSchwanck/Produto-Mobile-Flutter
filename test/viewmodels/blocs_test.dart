import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:produto/core/error/api_exception.dart';
import 'package:produto/core/session/sessao_service.dart';
import 'package:produto/data/models/dados_produto.dart';
import 'package:produto/data/models/produto.dart';
import 'package:produto/data/models/token_acesso.dart';
import 'package:produto/viewmodels/cadastro/cadastro_bloc.dart';
import 'package:produto/viewmodels/login/login_bloc.dart';
import 'package:produto/viewmodels/produto_form/produto_form_bloc.dart';
import 'package:produto/viewmodels/produtos/produtos_bloc.dart';
import 'package:produto/viewmodels/sessao/sessao_bloc.dart';
import 'package:produto/views/produtos/paginacao.dart';

import '../mocks.dart';

void main() {
  const cafe = Produto(id: 1, descricao: 'Café', preco: 10, estoque: 2);
  const cha = Produto(id: 2, descricao: 'Chá', preco: 5, estoque: 0);
  const dados = DadosProduto(descricao: 'Café', preco: 10, estoque: 2);
  const erro = ApiException('Falhou');

  late MockAuthRepository auth;
  late MockProdutoRepository repositorio;

  setUp(() {
    auth = MockAuthRepository();
    repositorio = MockProdutoRepository();
  });

  group('SessaoBloc', () {
    SessaoBloc criar(TokenAcesso? token) {
      final sessao = SessaoServiceImpl(TokenStorageEmMemoria(token));
      when(auth.sair).thenAnswer((_) => sessao.encerrar());
      return SessaoBloc(sessao, auth, duracaoSplash: Duration.zero);
    }

    for (final (nome, token, status) in [
      ('sem token', null, SessaoStatus.naoAutenticada),
      ('token válido', tokenValido(), SessaoStatus.autenticada),
      ('token expirado', tokenExpirado(), SessaoStatus.naoAutenticada),
    ]) {
      blocTest<SessaoBloc, SessaoState>(
        nome,
        build: () => criar(token),
        act: (bloc) => bloc.add(const SessaoVerificada()),
        wait: const Duration(milliseconds: 20),
        expect: () => [SessaoState(status)],
      );
    }

    blocTest<SessaoBloc, SessaoState>(
      'sair chama o logout uma vez e encerra a sessão',
      build: () => criar(tokenValido()),
      seed: () => const SessaoState(SessaoStatus.autenticada),
      act: (bloc) => bloc
        ..add(const SessaoSaidaSolicitada())
        ..add(const SessaoSaidaSolicitada()),
      wait: const Duration(milliseconds: 20),
      expect: () => const [
        SessaoState(SessaoStatus.autenticada, saindo: true),
        SessaoState(SessaoStatus.naoAutenticada),
      ],
      verify: (_) => verify(auth.sair).called(1),
    );
  });

  blocTest<LoginBloc, LoginState>(
    'login com falha expõe a mensagem',
    setUp: () =>
        when(() => auth.entrar(email: 'a', senha: 'b')).thenThrow(erro),
    build: () => LoginBloc(auth),
    act: (bloc) => bloc.add(const LoginEnviado(email: 'a', senha: 'b')),
    expect: () => const [
      LoginState(status: LoginStatus.enviando),
      LoginState(status: LoginStatus.falha, erro: 'Falhou'),
    ],
  );

  blocTest<CadastroBloc, CadastroState>(
    'cadastro com sucesso',
    setUp: () => when(
      () => auth.registrar(nome: 'n', email: 'a', senha: 'b'),
    ).thenAnswer((_) async {}),
    build: () => CadastroBloc(auth),
    act: (bloc) =>
        bloc.add(const CadastroEnviado(nome: 'n', email: 'a', senha: 'b')),
    expect: () => const [
      CadastroState(status: CadastroStatus.enviando),
      CadastroState(status: CadastroStatus.sucesso),
    ],
  );

  Future<void> esperar() =>
      Future<void>.delayed(const Duration(milliseconds: 5));

  group('ProdutosBloc', () {
    void verificarPagina(int pagina, {int vezes = 1}) => verify(
      () => repositorio.listar(pagina: pagina, tamanhoPagina: 10),
    ).called(vezes);

    blocTest<ProdutosBloc, ProdutosState>(
      'carrega a primeira página do servidor',
      setUp: () => simularServidor(repositorio, gerarProdutos(23)),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) => bloc.add(const ProdutosCarregados()),
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect(bloc.state.status, ProdutosStatus.sucesso);
        expect(bloc.state.itensDaPagina.map((p) => p.id), [
          for (var i = 1; i <= 10; i++) i,
        ]);
        expect(bloc.state.totalItens, 23);
        expect(bloc.state.totalPaginas, 3);
        expect(bloc.state.totalCadastrados, 23);
        verificarPagina(1);
        verifyNever(repositorio.listarTodos);
      },
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'troca de página pede a página ao servidor e ignora páginas inválidas',
      setUp: () => simularServidor(repositorio, gerarProdutos(23)),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) async {
        bloc.add(const ProdutosCarregados());
        await esperar();
        bloc.add(const ProdutosPaginaAlterada(2));
        await esperar();
        bloc.add(const ProdutosPaginaAlterada(9));
        await esperar();
      },
      verify: (bloc) {
        expect(bloc.state.paginaAtual, 2);
        expect(bloc.state.itensDaPagina.map((p) => p.id), [21, 22, 23]);
        verificarPagina(1);
        verificarPagina(3);
        verifyNoMoreInteractions(repositorio);
      },
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'pesquisa busca todas as páginas uma vez e filtra sem acento',
      setUp: () =>
          simularServidor(repositorio, [...gerarProdutos(20), cafe, cha]),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) async {
        bloc.add(const ProdutosCarregados());
        await esperar();
        bloc.add(const ProdutosBuscaAlterada('CAFE'));
        await esperar();
        expect(bloc.state.itensDaPagina, [cafe]);
        bloc.add(const ProdutosBuscaAlterada('ch'));
        await esperar();
        expect(bloc.state.itensDaPagina, [cha]);
        bloc.add(const ProdutosBuscaAlterada(''));
        await esperar();
      },
      verify: (bloc) {
        verify(repositorio.listarTodos).called(1);
        expect(bloc.state.emBusca, isFalse);
        expect(bloc.state.itensDaPagina.length, 10);
        expect(bloc.state.totalItens, 22);
      },
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'resultados da pesquisa são paginados no aparelho',
      setUp: () => simularServidor(repositorio, gerarProdutos(25)),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) async {
        bloc.add(const ProdutosBuscaAlterada('item'));
        await esperar();
        bloc.add(const ProdutosPaginaAlterada(2));
        await esperar();
      },
      verify: (bloc) {
        expect(bloc.state.totalPaginas, 3);
        expect(bloc.state.paginaAtual, 2);
        expect(bloc.state.itensDaPagina.map((p) => p.id), [21, 22, 23, 24, 25]);
        verifyNever(
          () => repositorio.listar(
            pagina: any(named: 'pagina'),
            tamanhoPagina: any(named: 'tamanhoPagina'),
          ),
        );
      },
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'excluir o único item da última página volta para a anterior',
      setUp: () => simularServidor(repositorio, gerarProdutos(11)),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) async {
        bloc.add(const ProdutosCarregados());
        await esperar();
        bloc.add(const ProdutosPaginaAlterada(1));
        await esperar();
        bloc.add(const ProdutoExcluido(11));
        await esperar();
      },
      verify: (bloc) {
        expect(bloc.state.paginaAtual, 0);
        expect(bloc.state.totalPaginas, 1);
        expect(bloc.state.totalItens, 10);
        expect(bloc.state.itensDaPagina.length, 10);
        expect(bloc.state.excluindo, isEmpty);
        expect(bloc.state.status, ProdutosStatus.sucesso);
      },
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'excluir avisa e completa a página com o próximo item',
      setUp: () => simularServidor(repositorio, gerarProdutos(12)),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) async {
        bloc.add(const ProdutosCarregados());
        await esperar();
        bloc.add(const ProdutoExcluido(3));
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect(bloc.state.itensDaPagina.map((p) => p.id), [
          1,
          2,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
        ]);
        expect(bloc.state.totalItens, 11);
      },
      expect: () => contains(
        isA<ProdutosState>().having(
          (s) => s.aviso,
          'aviso',
          const AvisoProdutos('Produto excluído.'),
        ),
      ),
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'mantém o produto quando a exclusão falha',
      setUp: () {
        simularServidor(repositorio, [cafe, cha]);
        when(() => repositorio.excluir(1)).thenThrow(erro);
      },
      build: () => ProdutosBloc(repositorio),
      act: (bloc) async {
        bloc.add(const ProdutosCarregados());
        await esperar();
        bloc.add(const ProdutoExcluido(1));
        await esperar();
      },
      verify: (bloc) {
        expect(bloc.state.itensDaPagina, [cafe, cha]);
        expect(bloc.state.aviso?.erro, isTrue);
        expect(bloc.state.excluindo, isEmpty);
      },
    );

    blocTest<ProdutosBloc, ProdutosState>(
      'falha ao carregar expõe a mensagem',
      setUp: () => when(
        () => repositorio.listar(
          pagina: any(named: 'pagina'),
          tamanhoPagina: any(named: 'tamanhoPagina'),
        ),
      ).thenThrow(erro),
      build: () => ProdutosBloc(repositorio),
      act: (bloc) => bloc.add(const ProdutosCarregados()),
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect(bloc.state.status, ProdutosStatus.falha);
        expect(bloc.state.erro, 'Falhou');
      },
    );

    test('paginação mostra reticências só quando faltam várias páginas', () {
      expect(Paginacao.paginasVisiveis(0, 3), [0, 1, 2]);
      expect(Paginacao.paginasVisiveis(0, 10), [0, 1, null, 9]);
      expect(Paginacao.paginasVisiveis(5, 10), [0, null, 4, 5, 6, null, 9]);
      expect(Paginacao.paginasVisiveis(2, 10), [0, 1, 2, 3, null, 9]);
    });
  });

  group('ProdutoFormBloc', () {
    blocTest<ProdutoFormBloc, ProdutoFormState>(
      'cria quando não há id',
      setUp: () =>
          when(() => repositorio.criar(dados)).thenAnswer((_) async {}),
      build: () => ProdutoFormBloc(repositorio),
      act: (bloc) => bloc.add(const ProdutoFormEnviado(dados)),
      expect: () => const [
        ProdutoFormState(status: ProdutoFormStatus.salvando),
        ProdutoFormState(status: ProdutoFormStatus.salvo),
      ],
    );

    blocTest<ProdutoFormBloc, ProdutoFormState>(
      'carrega e atualiza quando há id',
      setUp: () {
        when(() => repositorio.obter(1)).thenAnswer((_) async => cafe);
        when(() => repositorio.atualizar(1, dados)).thenAnswer((_) async {});
      },
      build: () => ProdutoFormBloc(repositorio, produtoId: 1),
      act: (bloc) async {
        bloc.add(const ProdutoFormIniciado());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ProdutoFormEnviado(dados));
      },
      verify: (bloc) {
        expect(bloc.state.status, ProdutoFormStatus.salvo);
        verify(() => repositorio.atualizar(1, dados)).called(1);
      },
    );
  });
}
