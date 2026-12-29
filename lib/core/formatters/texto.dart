abstract final class Texto {
  static const _acentuadas = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const _simples = 'aaaaaeeeeiiiiooooouuuucn';

  static String normalizar(String texto) =>
      texto.trim().toLowerCase().split('').map((letra) {
        final indice = _acentuadas.indexOf(letra);
        return indice < 0 ? letra : _simples[indice];
      }).join();
}
