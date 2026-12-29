import 'moeda.dart';

abstract final class Validadores {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const _estoqueMaximo = 2147483647;

  static String? email(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe o e-mail.';
    if (!_email.hasMatch(texto)) return 'Informe um e-mail válido.';
    return null;
  }

  static String? senhaObrigatoria(String? valor) =>
      (valor ?? '').isEmpty ? 'Informe a senha.' : null;

  static String? novaSenha(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) return 'Informe a senha.';
    if (texto.length < 6) return 'Use pelo menos 6 caracteres.';
    return null;
  }

  static String? nome(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe o nome.';
    if (texto.length < 3) return 'Use pelo menos 3 caracteres.';
    return null;
  }

  static String? descricao(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe a descrição.';
    if (texto.length < 2) return 'Use pelo menos 2 caracteres.';
    return null;
  }

  static String? preco(String? valor) =>
      Moeda.interpretar(valor ?? '') == null ? 'Informe o preço.' : null;

  static String? estoque(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe o estoque.';
    final quantidade = int.tryParse(texto);
    if (quantidade == null || quantidade < 0 || quantidade > _estoqueMaximo) {
      return 'Informe uma quantidade válida.';
    }
    return null;
  }
}
