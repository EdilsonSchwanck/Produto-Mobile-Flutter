import 'package:flutter_test/flutter_test.dart';
import 'package:produto/core/formatters/moeda.dart';
import 'package:produto/core/formatters/texto.dart';
import 'package:produto/core/formatters/validadores.dart';

void main() {
  String digitar(String texto) => MoedaInputFormatter()
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: texto))
      .text;

  test('formata o preço durante a digitação', () {
    expect(digitar('5'), '0,05');
    expect(digitar('123456'), '1.234,56');
    expect(digitar(''), '');
  });

  test('interpreta o preço formatado', () {
    expect(Moeda.interpretar('1.234,56'), 1234.56);
    expect(Moeda.interpretar(Moeda.formatarCampo(12.5)), 12.5);
    expect(Moeda.interpretar(''), isNull);
  });

  test('normaliza acentos e maiúsculas', () {
    expect(Texto.normalizar(' Café MAÇÃ '), 'cafe maca');
  });

  test('valida os campos', () {
    expect(Validadores.email('invalido'), isNotNull);
    expect(Validadores.email('a@b.com'), isNull);
    expect(Validadores.novaSenha('12345'), isNotNull);
    expect(Validadores.estoque('2147483648'), isNotNull);
    expect(Validadores.estoque('0'), isNull);
  });
}
