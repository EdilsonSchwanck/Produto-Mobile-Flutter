import '../../data/models/token_acesso.dart';

abstract interface class TokenStorage {
  Future<TokenAcesso?> ler();

  Future<void> salvar(TokenAcesso token);

  Future<void> remover();
}
