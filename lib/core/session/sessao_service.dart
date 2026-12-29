import 'dart:async';

import '../../data/models/token_acesso.dart';
import 'token_storage.dart';

enum EventoSessao { iniciada, encerrada, expirada }

abstract interface class SessaoService {
  Stream<EventoSessao> get eventos;

  Future<String?> obterToken();

  Future<void> iniciar(TokenAcesso token);

  Future<void> encerrar({bool expirada = false});
}

class SessaoServiceImpl implements SessaoService {
  SessaoServiceImpl(this._storage);

  final TokenStorage _storage;
  final _controlador = StreamController<EventoSessao>.broadcast();

  @override
  Stream<EventoSessao> get eventos => _controlador.stream;

  @override
  Future<String?> obterToken() async {
    final token = await _storage.ler();
    if (token == null || token.expirado) return null;
    return token.token;
  }

  @override
  Future<void> iniciar(TokenAcesso token) async {
    await _storage.salvar(token);
    _controlador.add(EventoSessao.iniciada);
  }

  @override
  Future<void> encerrar({bool expirada = false}) async {
    await _storage.remover();
    _controlador.add(expirada ? EventoSessao.expirada : EventoSessao.encerrada);
  }
}
