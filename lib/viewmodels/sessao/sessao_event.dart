part of 'sessao_bloc.dart';

sealed class SessaoEvent extends Equatable {
  const SessaoEvent();

  @override
  List<Object?> get props => [];
}

final class SessaoVerificada extends SessaoEvent {
  const SessaoVerificada();
}

final class SessaoSaidaSolicitada extends SessaoEvent {
  const SessaoSaidaSolicitada();
}

final class _SessaoAlterada extends SessaoEvent {
  const _SessaoAlterada(this.evento);

  final EventoSessao evento;

  @override
  List<Object?> get props => [evento];
}
