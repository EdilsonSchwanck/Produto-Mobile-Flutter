part of 'login_bloc.dart';

final class LoginEnviado extends Equatable {
  const LoginEnviado({required this.email, required this.senha});

  final String email;
  final String senha;

  @override
  List<Object?> get props => [email, senha];
}
