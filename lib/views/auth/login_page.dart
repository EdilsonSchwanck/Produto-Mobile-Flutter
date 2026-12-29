import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/formatters/validadores.dart';
import '../../data/repositories/auth_repository.dart';
import '../../viewmodels/login/login_bloc.dart';
import '../widgets/avisos.dart';
import '../widgets/botao_carregando.dart';
import '../widgets/campo_senha.dart';
import 'auth_layout.dart';
import 'cadastro_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({this.sessaoExpirada = false, super.key});

  final bool sessaoExpirada;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(context.read<AuthRepository>()),
      child: _LoginView(sessaoExpirada: sessaoExpirada),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView({required this.sessaoExpirada});

  final bool sessaoExpirada;

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formulario = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.sessaoExpirada) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          mostrarAviso(context, 'Sua sessão expirou. Entre novamente.');
        }
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _entrar() {
    final bloc = context.read<LoginBloc>();
    if (bloc.state.status == LoginStatus.enviando) return;
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    bloc.add(LoginEnviado(email: _email.text.trim(), senha: _senha.text));
  }

  Future<void> _abrirCadastro() async {
    final email = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const CadastroPage()));
    if (!mounted || email == null) return;
    _email.text = email;
    _senha.clear();
    mostrarAviso(context, 'Conta criada. Entre com sua senha.');
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return AuthLayout(
      titulo: 'Acesse sua conta',
      subtitulo: ' ',
      child: Form(
        key: _formulario,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                validator: Validadores.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              CampoSenha(
                controlador: _senha,
                validador: Validadores.senhaObrigatoria,
                aoConcluir: _entrar,
              ),
              const SizedBox(height: 28),
              BlocConsumer<LoginBloc, LoginState>(
                listenWhen: (_, atual) => atual.status == LoginStatus.falha,
                listener: (context, state) =>
                    mostrarAviso(context, state.erro!, erro: true),
                builder: (_, state) => BotaoCarregando(
                  texto: 'Entrar',
                  carregando: state.status == LoginStatus.enviando,
                  aoPressionar: _entrar,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Ainda não tem conta?',
                    style: TextStyle(color: cores.onSurfaceVariant),
                  ),
                  TextButton(
                    onPressed: _abrirCadastro,
                    child: const Text(
                      'Criar conta',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
