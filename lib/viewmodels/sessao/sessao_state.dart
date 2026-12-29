part of 'sessao_bloc.dart';

enum SessaoStatus { verificando, autenticada, naoAutenticada }

final class SessaoState extends Equatable {
  const SessaoState(this.status, {this.expirada = false, this.saindo = false});

  final SessaoStatus status;
  final bool expirada;
  final bool saindo;

  @override
  List<Object?> get props => [status, expirada, saindo];
}
