import 'package:flutter/material.dart';

class CampoSenha extends StatefulWidget {
  const CampoSenha({
    required this.controlador,
    required this.validador,
    required this.aoConcluir,
    this.nova = false,
    super.key,
  });

  final TextEditingController controlador;
  final FormFieldValidator<String> validador;
  final VoidCallback aoConcluir;
  final bool nova;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      validator: widget.validador,
      obscureText: _oculta,
      autocorrect: false,
      enableSuggestions: false,
      maxLength: widget.nova ? 100 : null,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => widget.aoConcluir(),
      autofillHints: [
        widget.nova ? AutofillHints.newPassword : AutofillHints.password,
      ],
      decoration: InputDecoration(
        labelText: 'Senha',
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _oculta ? 'Mostrar senha' : 'Ocultar senha',
          onPressed: () => setState(() => _oculta = !_oculta),
          icon: Icon(
            _oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}
