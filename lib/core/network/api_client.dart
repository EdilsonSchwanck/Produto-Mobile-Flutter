abstract interface class ApiClient {
  Future<Object?> get(String caminho);

  Future<Object?> post(
    String caminho,
    Map<String, dynamic> corpo, {
    bool autenticada = true,
    bool encerrarSessaoSe401 = true,
  });

  Future<Object?> put(String caminho, Map<String, dynamic> corpo);

  Future<Object?> delete(String caminho);
}
