import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../error/api_exception.dart';
import '../session/sessao_service.dart';
import 'api_client.dart';

class HttpApiClient implements ApiClient {
  HttpApiClient({
    required http.Client cliente,
    required SessaoService sessao,
    required String baseUrl,
    Duration tempoLimite = ApiConfig.tempoLimite,
  }) : _cliente = cliente,
       _sessao = sessao,
       _baseUrl = baseUrl,
       _tempoLimite = tempoLimite;

  final http.Client _cliente;
  final SessaoService _sessao;
  final String _baseUrl;
  final Duration _tempoLimite;

  @override
  Future<Object?> get(String caminho) => _enviar('GET', caminho);

  @override
  Future<Object?> post(
    String caminho,
    Map<String, dynamic> corpo, {
    bool autenticada = true,
    bool encerrarSessaoSe401 = true,
  }) => _enviar(
    'POST',
    caminho,
    corpo: corpo,
    autenticada: autenticada,
    encerrarSessaoSe401: encerrarSessaoSe401,
  );

  @override
  Future<Object?> put(String caminho, Map<String, dynamic> corpo) =>
      _enviar('PUT', caminho, corpo: corpo);

  @override
  Future<Object?> delete(String caminho) => _enviar('DELETE', caminho);

  Future<Object?> _enviar(
    String metodo,
    String caminho, {
    Map<String, dynamic>? corpo,
    bool autenticada = true,
    bool encerrarSessaoSe401 = true,
  }) async {
    final requisicao = http.Request(metodo, Uri.parse('$_baseUrl$caminho'));
    requisicao.headers['Accept'] = 'application/json';

    if (corpo != null) {
      requisicao.headers['Content-Type'] = 'application/json; charset=utf-8';
      requisicao.body = jsonEncode(corpo);
    }

    if (autenticada) {
      final token = await _sessao.obterToken();
      if (token != null) {
        requisicao.headers['Authorization'] = 'Bearer $token';
      }
    }

    final resposta = await _executar(requisicao);
    final conteudo = _decodificar(resposta);
    final sucesso = resposta.statusCode >= 200 && resposta.statusCode < 300;

    if (sucesso && conteudo?['sucesso'] != false) {
      return conteudo?['dados'];
    }

    if (resposta.statusCode == 401 && autenticada && encerrarSessaoSe401) {
      await _sessao.encerrar(expirada: true);
      throw const ApiException(
        'Sua sessão expirou. Entre novamente.',
        statusCode: 401,
      );
    }

    throw ApiException(
      _mensagemDeErro(conteudo),
      statusCode: resposta.statusCode,
    );
  }

  Future<http.Response> _executar(http.Request requisicao) async {
    try {
      return await _cliente
          .send(requisicao)
          .then(http.Response.fromStream)
          .timeout(_tempoLimite);
    } on TimeoutException {
      throw const ApiException('O servidor demorou para responder.');
    } on Exception {
      throw const ApiException('Não foi possível conectar ao servidor.');
    }
  }

  Map<String, dynamic>? _decodificar(http.Response resposta) {
    if (resposta.bodyBytes.isEmpty) return null;
    try {
      final json = jsonDecode(utf8.decode(resposta.bodyBytes));
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }

  String _mensagemDeErro(Map<String, dynamic>? conteudo) {
    final mensagem = conteudo?['mensagem'];
    if (mensagem is String && mensagem.isNotEmpty) return mensagem;
    return 'Ocorreu um erro inesperado. Tente novamente.';
  }
}
