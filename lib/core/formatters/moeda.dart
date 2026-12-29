import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

abstract final class Moeda {
  static final _comSimbolo = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
  );
  static final _semSimbolo = NumberFormat('#,##0.00', 'pt_BR');

  static String formatar(double valor) => _comSimbolo.format(valor);

  static String formatarCampo(double valor) => _semSimbolo.format(valor);

  static double? interpretar(String texto) {
    final digitos = somenteDigitos(texto);
    if (digitos.isEmpty) return null;
    final centavos = int.tryParse(digitos);
    return centavos == null ? null : centavos / 100;
  }

  static String somenteDigitos(String texto) =>
      texto.replaceAll(RegExp(r'\D'), '');
}

class MoedaInputFormatter extends TextInputFormatter {
  static const _maximoDigitos = 15;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = Moeda.somenteDigitos(newValue.text);
    if (digitos.isEmpty) return TextEditingValue.empty;

    final anteriores = Moeda.somenteDigitos(oldValue.text);
    if (digitos.length > _maximoDigitos &&
        digitos.length >= anteriores.length) {
      return oldValue;
    }

    final valor = Moeda.interpretar(digitos);
    if (valor == null) return oldValue;

    final texto = Moeda.formatarCampo(valor);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
