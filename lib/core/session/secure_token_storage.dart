import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/token_acesso.dart';
import 'token_storage.dart';

class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._storage);

  static const _chaveToken = 'token_acesso';
  static const _chaveExpiracao = 'token_expiracao';

  final FlutterSecureStorage _storage;

  @override
  Future<TokenAcesso?> ler() async {
    try {
      final token = await _storage.read(key: _chaveToken);
      final expiracao = DateTime.tryParse(
        await _storage.read(key: _chaveExpiracao) ?? '',
      );
      if (token == null || expiracao == null) return null;
      return TokenAcesso(token: token, expiraEm: expiracao);
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> salvar(TokenAcesso token) async {
    await _storage.write(key: _chaveToken, value: token.token);
    await _storage.write(
      key: _chaveExpiracao,
      value: token.expiraEm.toIso8601String(),
    );
  }

  @override
  Future<void> remover() async {
    await _storage.delete(key: _chaveToken);
    await _storage.delete(key: _chaveExpiracao);
  }
}
