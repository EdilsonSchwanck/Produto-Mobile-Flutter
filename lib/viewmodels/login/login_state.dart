part of 'login_bloc.dart';

enum LoginStatus { inicial, enviando, sucesso, falha }

final class LoginState extends Equatable {
  const LoginState({this.status = LoginStatus.inicial, this.erro});

  final LoginStatus status;
  final String? erro;

  @override
  List<Object?> get props => [status, erro];
}
