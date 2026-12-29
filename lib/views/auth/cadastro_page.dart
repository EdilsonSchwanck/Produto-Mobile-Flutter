import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/formatters/validadores.dart';
import '../../data/repositories/auth_repository.dart';
import '../../viewmodels/cadastro/cadastro_bloc.dart';
import '../widgets/avisos.dart';
import '../widgets/botao_carregando.dart';
import '../widgets/campo_senha.dart';
import 'auth_layout.dart';

class CadastroPage extends StatelessWidget {
  const CadastroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CadastroBloc(context.read<AuthRepository>()),
      child: const _CadastroView(),
    );
  }
}

class _CadastroView extends StatefulWidget {
  const _CadastroView();

  @override
  State<_CadastroView> createState() => _CadastroViewState();
}

class _CadastroViewState extends State<_CadastroView> {
  final _formulario = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _cadastrar() {
    final bloc = context.read<CadastroBloc>();
    if (bloc.state.status == CadastroStatus.enviando) return;
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    bloc.add(
      CadastroEnviado(
        nome: _nome.text.trim(),
        email: _email.text.trim(),
        senha: _senha.text,
      ),
    );
  }

  void _aoMudarEstado(BuildContext context, CadastroState state) {
    if (state.status == CadastroStatus.sucesso) {
      Navigator.of(context).pop(_email.text.trim());
    } else if (state.status == CadastroStatus.falha) {
      mostrarAviso(context, state.erro!, erro: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      titulo: 'Crie sua conta',
      subtitulo: ' ',
      mostrarVoltar: true,
      child: Form(
        key: _formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nome,
              validator: Validadores.nome,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nome',
                counterText: '',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              validator: Validadores.email,
              maxLength: 150,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                counterText: '',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            CampoSenha(
              controlador: _senha,
              validador: Validadores.novaSenha,
              aoConcluir: _cadastrar,
              nova: true,
            ),
            const SizedBox(height: 28),
            BlocConsumer<CadastroBloc, CadastroState>(
              listener: _aoMudarEstado,
              builder: (_, state) => BotaoCarregando(
                texto: 'Cadastrar',
                carregando: state.status == CadastroStatus.enviando,
                aoPressionar: _cadastrar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
