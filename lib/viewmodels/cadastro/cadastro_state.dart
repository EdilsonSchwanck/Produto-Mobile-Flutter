part of 'cadastro_bloc.dart';

enum CadastroStatus { inicial, enviando, sucesso, falha }

final class CadastroState extends Equatable {
  const CadastroState({this.status = CadastroStatus.inicial, this.erro});

  final CadastroStatus status;
  final String? erro;

  @override
  List<Object?> get props => [status, erro];
}
