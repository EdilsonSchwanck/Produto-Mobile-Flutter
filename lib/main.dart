import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'core/config/api_config.dart';
import 'core/network/http_api_client.dart';
import 'core/session/secure_token_storage.dart';
import 'core/session/sessao_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/produto_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final sessao = SessaoServiceImpl(
    const SecureTokenStorage(FlutterSecureStorage()),
  );
  final api = HttpApiClient(
    cliente: http.Client(),
    sessao: sessao,
    baseUrl: ApiConfig.baseUrl,
  );

  runApp(
    ProdutoApp(
      sessao: sessao,
      authRepository: AuthRepositoryImpl(api: api, sessao: sessao),
      produtoRepository: ProdutoRepositoryImpl(api),
    ),
  );
}
