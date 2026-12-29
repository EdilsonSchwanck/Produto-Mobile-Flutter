import 'package:flutter/material.dart';

class CampoBusca extends StatefulWidget {
  const CampoBusca({required this.aoAlterar, super.key});

  final ValueChanged<String> aoAlterar;

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  final _controlador = TextEditingController();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _limpar() {
    _controlador.clear();
    widget.aoAlterar('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controlador,
      onChanged: widget.aoAlterar,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Pesquisar por descrição',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: ValueListenableBuilder(
          valueListenable: _controlador,
          builder: (_, valor, _) => valor.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Limpar pesquisa',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _limpar,
                ),
        ),
      ),
    );
  }
}
