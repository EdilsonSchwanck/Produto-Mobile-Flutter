part of 'cadastro_bloc.dart';

final class CadastroEnviado extends Equatable {
  const CadastroEnviado({
    required this.nome,
    required this.email,
    required this.senha,
  });

  final String nome;
  final String email;
  final String senha;

  @override
  List<Object?> get props => [nome, email, senha];
}
