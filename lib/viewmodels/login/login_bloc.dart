import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/api_exception.dart';
import '../../data/repositories/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEnviado, LoginState> {
  LoginBloc(this._repositorio) : super(const LoginState()) {
    on<LoginEnviado>(_aoEnviar);
  }

  final AuthRepository _repositorio;

  Future<void> _aoEnviar(LoginEnviado event, Emitter<LoginState> emit) async {
    emit(const LoginState(status: LoginStatus.enviando));
    try {
      await _repositorio.entrar(email: event.email, senha: event.senha);
      emit(const LoginState(status: LoginStatus.sucesso));
    } on ApiException catch (e) {
      emit(LoginState(status: LoginStatus.falha, erro: e.mensagem));
    }
  }
}
