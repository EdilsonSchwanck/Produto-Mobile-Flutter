import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:produto/core/error/api_exception.dart';
import 'package:produto/core/network/http_api_client.dart';
import 'package:produto/core/session/sessao_service.dart';

import '../mocks.dart';

void main() {
  late TokenStorageEmMemoria storage;
  late SessaoServiceImpl sessao;

  setUp(() {
    storage = TokenStorageEmMemoria(tokenValido());
    sessao = SessaoServiceImpl(storage);
  });

  HttpApiClient criar(MockClientHandler resposta) => HttpApiClient(
    cliente: MockClient(resposta),
    sessao: sessao,
    baseUrl: 'http://api',
  );

  http.Response json(Object corpo, int status) =>
      http.Response.bytes(utf8.encode(jsonEncode(corpo)), status);

  test('envia o token e devolve os dados', () async {
    late http.Request enviada;
    final api = criar((requisicao) async {
      enviada = requisicao;
      return json({'sucesso': true, 'dados': []}, 200);
    });

    expect(await api.get('/api/produtos'), isEmpty);
    expect(enviada.headers['Authorization'], 'Bearer jwt');
    expect(enviada.url.toString(), 'http://api/api/produtos');
  });

  test('não envia o token em rotas públicas', () async {
    late http.Request enviada;
    final api = criar((requisicao) async {
      enviada = requisicao;
      return json({'sucesso': true}, 200);
    });

    await api.post('/api/auth/login', {}, autenticada: false);
    expect(enviada.headers.containsKey('Authorization'), isFalse);
  });

  test('401 autenticado encerra a sessão', () async {
    final api = criar((_) async => json({'sucesso': false}, 401));
    expectLater(sessao.eventos, emits(EventoSessao.expirada));

    await expectLater(api.get('/api/produtos'), throwsA(isA<ApiException>()));
    expect(storage.token, isNull);
  });

  test('401 no logout não sinaliza sessão expirada', () async {
    final api = criar((_) async => json({'sucesso': false}, 401));
    final eventos = <EventoSessao>[];
    sessao.eventos.listen(eventos.add);

    await expectLater(
      api.post('/api/auth/logout', {}, encerrarSessaoSe401: false),
      throwsA(isA<ApiException>()),
    );
    expect(eventos, isEmpty);
  });

  test('401 no login mostra a mensagem da API', () async {
    final api = criar(
      (_) async => json({'sucesso': false, 'mensagem': 'Senha inválida.'}, 401),
    );

    await expectLater(
      api.post('/api/auth/login', {}, autenticada: false),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensagem,
          'mensagem',
          'Senha inválida.',
        ),
      ),
    );
    expect(storage.token, isNotNull);
  });

  test('falha de rede vira ApiException', () {
    final api = criar((_) async => throw http.ClientException('offline'));
    expect(api.get('/'), throwsA(isA<ApiException>()));
  });
}
