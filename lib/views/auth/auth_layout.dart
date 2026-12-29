import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../widgets/logo_marca.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.titulo,
    required this.subtitulo,
    required this.child,
    this.mostrarVoltar = false,
    super.key,
  });

  final String titulo;
  final String subtitulo;
  final Widget child;
  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.barraSobreMarca,
      child: Scaffold(
        backgroundColor: AppTheme.corMarca,
        body: LayoutBuilder(
          builder: (_, limites) => SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: limites.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Cabecalho(
                      titulo: titulo,
                      subtitulo: subtitulo,
                      mostrarVoltar: mostrarVoltar,
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: cores.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 480),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  32,
                                  24,
                                  24,
                                ),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({
    required this.titulo,
    required this.subtitulo,
    required this.mostrarVoltar,
  });

  final String titulo;
  final String subtitulo;
  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return ClipRect(
      child: Stack(
        children: [
          Positioned(
            right: -48,
            top: 24,
            child: Icon(
              Icons.inventory_2_rounded,
              size: 220,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, mostrarVoltar ? 8 : 48, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mostrarVoltar)
                    Transform.translate(
                      offset: const Offset(-12, 0),
                      child: const BackButton(color: Colors.white),
                    )
                  else
                    const LogoMarca(),
                  SizedBox(height: mostrarVoltar ? 12 : 28),
                  Text(
                    titulo,
                    style: textos.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitulo,
                    style: textos.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
