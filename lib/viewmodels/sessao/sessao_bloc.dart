import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/session/sessao_service.dart';
import '../../data/repositories/auth_repository.dart';

part 'sessao_event.dart';
part 'sessao_state.dart';

class SessaoBloc extends Bloc<SessaoEvent, SessaoState> {
  SessaoBloc(
    this._sessao,
    this._repositorio, {
    Duration duracaoSplash = const Duration(seconds: 2),
  }) : _duracaoSplash = duracaoSplash,
       super(const SessaoState(SessaoStatus.verificando)) {
    on<SessaoVerificada>(_aoVerificar);
    on<SessaoSaidaSolicitada>(_aoSair);
    on<_SessaoAlterada>(_aoAlterar);
    _assinatura = _sessao.eventos.listen(
      (evento) => add(_SessaoAlterada(evento)),
    );
  }

  final SessaoService _sessao;
  final AuthRepository _repositorio;
  final Duration _duracaoSplash;
  late final StreamSubscription<EventoSessao> _assinatura;

  Future<void> _aoVerificar(
    SessaoVerificada event,
    Emitter<SessaoState> emit,
  ) async {
    final espera = Future<void>.delayed(_duracaoSplash);
    final token = await _sessao.obterToken();
    await espera;
    emit(
      SessaoState(
        token == null ? SessaoStatus.naoAutenticada : SessaoStatus.autenticada,
      ),
    );
  }

  Future<void> _aoSair(
    SessaoSaidaSolicitada event,
    Emitter<SessaoState> emit,
  ) async {
    if (state.saindo) return;
    emit(SessaoState(state.status, saindo: true));
    await _repositorio.sair();
  }

  void _aoAlterar(_SessaoAlterada event, Emitter<SessaoState> emit) {
    emit(switch (event.evento) {
      EventoSessao.iniciada => const SessaoState(SessaoStatus.autenticada),
      EventoSessao.encerrada => const SessaoState(SessaoStatus.naoAutenticada),
      EventoSessao.expirada => const SessaoState(
        SessaoStatus.naoAutenticada,
        expirada: true,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _assinatura.cancel();
    return super.close();
  }
}
