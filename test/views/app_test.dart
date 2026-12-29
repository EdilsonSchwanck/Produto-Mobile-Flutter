import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:produto/app.dart';
import 'package:produto/core/session/sessao_service.dart';
import 'package:produto/data/models/dados_produto.dart';
import 'package:produto/data/models/produto.dart';
import 'package:produto/views/auth/login_page.dart';
import 'package:produto/views/produtos/produtos_page.dart';
import 'package:produto/views/splash/splash_page.dart';

import '../mocks.dart';

void main() {
  late MockAuthRepository auth;
  late MockProdutoRepository repositorio;
  late TokenStorageEmMemoria storage;
  late SessaoServiceImpl sessao;

  const cafe = Produto(id: 1, descricao: 'Café', preco: 10, estoque: 2);
  const cha = Produto(id: 2, descricao: 'Chá', preco: 5, estoque: 0);

  setUp(() {
    auth = MockAuthRepository();
    repositorio = MockProdutoRepository();
    storage = TokenStorageEmMemoria();
    sessao = SessaoServiceImpl(storage);
    when(auth.sair).thenAnswer((_) => sessao.encerrar());
    simularServidor(repositorio, [cafe, cha]);
  });

  Future<void> abrir(WidgetTester tester) async {
    await tester.pumpWidget(
      ProdutoApp(
        sessao: sessao,
        authRepository: auth,
        produtoRepository: repositorio,
      ),
    );
    expect(find.byType(SplashPage), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets('splash, login e saída', (tester) async {
    when(
      () => auth.entrar(email: 'a@b.com', senha: '123456'),
    ).thenAnswer((_) => sessao.iniciar(tokenValido()));

    await abrir(tester);
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.byType(ProdutosPage), findsOneWidget);
    expect(find.text('Café'), findsOneWidget);

    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(storage.token, isNull);
  });

  testWidgets('pesquisa e exclui', (tester) async {
    storage.token = tokenValido();

    await abrir(tester);
    await tester.enterText(find.byType(TextField), 'cha');
    await tester.pumpAndSettle();
    expect(find.text('Café'), findsNothing);

    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Chá'), findsNothing);
    verify(() => repositorio.excluir(2)).called(1);
  });

  testWidgets('edita um produto', (tester) async {
    const dados = DadosProduto(descricao: 'Café', preco: 25.9, estoque: 2);
    storage.token = tokenValido();
    when(() => repositorio.obter(1)).thenAnswer((_) async => cafe);
    when(() => repositorio.atualizar(1, dados)).thenAnswer((_) async {});

    await abrir(tester);
    await tester.tap(find.text('Café'));
    await tester.pumpAndSettle();
    expect(find.text('10,00'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '2590');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    verify(() => repositorio.atualizar(1, dados)).called(1);
    expect(find.byType(ProdutosPage), findsOneWidget);
  });

  testWidgets('pagina a lista', (tester) async {
    storage.token = tokenValido();
    simularServidor(repositorio, gerarProdutos(12));

    await abrir(tester);
    expect(find.text('Item 1'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('Mostrando 1 a 10 de 12'), findsOneWidget);

    await tester.tap(find.byTooltip('Próxima página'));
    await tester.pumpAndSettle();
    expect(find.text('Item 1'), findsNothing);
    expect(find.text('Item 11'), findsOneWidget);
    expect(find.text('Mostrando 11 a 12 de 12'), findsOneWidget);
    verify(() => repositorio.listar(pagina: 2, tamanhoPagina: 10)).called(1);
  });

  testWidgets('sessão expirada volta ao login', (tester) async {
    storage.token = tokenValido();
    await abrir(tester);
    await sessao.encerrar(expirada: true);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Sua sessão expirou. Entre novamente.'), findsOneWidget);
  });
}
