import 'dart:async';

import '../../core/error/api_exception.dart';
import '../../core/network/api_client.dart';
import '../../core/session/sessao_service.dart';
import '../models/token_acesso.dart';

abstract interface class AuthRepository {
  Future<void> entrar({required String email, required String senha});

  Future<void> registrar({
    required String nome,
    required String email,
    required String senha,
  });

  Future<void> sair();
}

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required ApiClient api,
    required SessaoService sessao,
  }) : _api = api,
       _sessao = sessao;

  static const _limiteSaida = Duration(seconds: 5);

  final ApiClient _api;
  final SessaoService _sessao;

  @override
  Future<void> entrar({required String email, required String senha}) async {
    final dados = await _api.post('/api/auth/login', {
      'email': email,
      'senha': senha,
    }, autenticada: false);
    await _sessao.iniciar(TokenAcesso.fromJson(dados as Map<String, dynamic>));
  }

  @override
  Future<void> registrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    await _api.post('/api/auth/registrar', {
      'nome': nome,
      'email': email,
      'senha': senha,
    }, autenticada: false);
  }

  @override
  Future<void> sair() async {
    try {
      await _api
          .post('/api/auth/logout', const {}, encerrarSessaoSe401: false)
          .timeout(_limiteSaida);
    } on ApiException {
      return;
    } on TimeoutException {
      return;
    } finally {
      await _sessao.encerrar();
    }
  }
}
