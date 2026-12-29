import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/session/sessao_service.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/produto_repository.dart';
import 'viewmodels/sessao/sessao_bloc.dart';
import 'views/auth/login_page.dart';
import 'views/produtos/produtos_page.dart';
import 'views/splash/splash_page.dart';

class ProdutoApp extends StatefulWidget {
  const ProdutoApp({
    required this.sessao,
    required this.authRepository,
    required this.produtoRepository,
    super.key,
  });

  final SessaoService sessao;
  final AuthRepository authRepository;
  final ProdutoRepository produtoRepository;

  @override
  State<ProdutoApp> createState() => _ProdutoAppState();
}

class _ProdutoAppState extends State<ProdutoApp> {
  final _navegador = GlobalKey<NavigatorState>();

  void _aoMudarSessao(BuildContext context, SessaoState state) {
    final pagina = switch (state.status) {
      SessaoStatus.verificando => const SplashPage(),
      SessaoStatus.autenticada => const ProdutosPage(),
      SessaoStatus.naoAutenticada => LoginPage(sessaoExpirada: state.expirada),
    };
    _navegador.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => pagina),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.produtoRepository),
      ],
      child: BlocProvider(
        create: (_) =>
            SessaoBloc(widget.sessao, widget.authRepository)
              ..add(const SessaoVerificada()),
        child: BlocListener<SessaoBloc, SessaoState>(
          listenWhen: (anterior, atual) => anterior.status != atual.status,
          listener: _aoMudarSessao,
          child: MaterialApp(
            navigatorKey: _navegador,
            title: 'Produtos',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.claro,
            darkTheme: AppTheme.escuro,
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const SplashPage(),
          ),
        ),
      ),
    );
  }
}
