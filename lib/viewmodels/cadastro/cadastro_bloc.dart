import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/api_exception.dart';
import '../../data/repositories/auth_repository.dart';

part 'cadastro_event.dart';
part 'cadastro_state.dart';

class CadastroBloc extends Bloc<CadastroEnviado, CadastroState> {
  CadastroBloc(this._repositorio) : super(const CadastroState()) {
    on<CadastroEnviado>(_aoEnviar);
  }

  final AuthRepository _repositorio;

  Future<void> _aoEnviar(
    CadastroEnviado event,
    Emitter<CadastroState> emit,
  ) async {
    emit(const CadastroState(status: CadastroStatus.enviando));
    try {
      await _repositorio.registrar(
        nome: event.nome,
        email: event.email,
        senha: event.senha,
      );
      emit(const CadastroState(status: CadastroStatus.sucesso));
    } on ApiException catch (e) {
      emit(CadastroState(status: CadastroStatus.falha, erro: e.mensagem));
    }
  }
}
