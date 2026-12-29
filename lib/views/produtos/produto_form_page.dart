import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/formatters/moeda.dart';
import '../../core/formatters/validadores.dart';
import '../../data/models/dados_produto.dart';
import '../../data/models/produto.dart';
import '../../data/repositories/produto_repository.dart';
import '../../viewmodels/produto_form/produto_form_bloc.dart';
import '../widgets/avisos.dart';
import '../widgets/botao_carregando.dart';
import '../widgets/mensagem_central.dart';

class ProdutoFormPage extends StatelessWidget {
  const ProdutoFormPage({this.produtoId, super.key});

  final int? produtoId;

  void _aoMudarEstado(BuildContext context, ProdutoFormState state) {
    if (state.status == ProdutoFormStatus.salvo) {
      Navigator.of(context).pop(true);
    } else if (state.status == ProdutoFormStatus.falhaAoSalvar) {
      mostrarAviso(context, state.erro!, erro: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProdutoFormBloc(
        context.read<ProdutoRepository>(),
        produtoId: produtoId,
      )..add(const ProdutoFormIniciado()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(produtoId == null ? 'Novo produto' : 'Editar produto'),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
        ),
        body: SafeArea(
          child: BlocConsumer<ProdutoFormBloc, ProdutoFormState>(
            listener: _aoMudarEstado,
            builder: (context, state) => switch (state.status) {
              ProdutoFormStatus.carregando => const Center(
                child: CircularProgressIndicator(),
              ),
              ProdutoFormStatus.falhaAoCarregar => MensagemCentral(
                icone: Icons.error_outline,
                titulo: state.erro!,
                textoAcao: 'Tentar novamente',
                aoAcionar: () => context.read<ProdutoFormBloc>().add(
                  const ProdutoFormIniciado(),
                ),
              ),
              _ => _Formulario(
                produto: state.produto,
                salvando: state.status == ProdutoFormStatus.salvando,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Formulario extends StatefulWidget {
  const _Formulario({required this.produto, required this.salvando});

  final Produto? produto;
  final bool salvando;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  final _formulario = GlobalKey<FormState>();
  late final TextEditingController _descricao;
  late final TextEditingController _preco;
  late final TextEditingController _estoque;

  @override
  void initState() {
    super.initState();
    final produto = widget.produto;
    _descricao = TextEditingController(text: produto?.descricao);
    _preco = TextEditingController(
      text: produto == null ? null : Moeda.formatarCampo(produto.preco),
    );
    _estoque = TextEditingController(text: produto?.estoque.toString());
  }

  @override
  void dispose() {
    _descricao.dispose();
    _preco.dispose();
    _estoque.dispose();
    super.dispose();
  }

  void _salvar() {
    if (widget.salvando || !_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ProdutoFormBloc>().add(
      ProdutoFormEnviado(
        DadosProduto(
          descricao: _descricao.text.trim(),
          preco: Moeda.interpretar(_preco.text)!,
          estoque: int.parse(_estoque.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formulario,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              children: [
                TextFormField(
                  controller: _descricao,
                  validator: Validadores.descricao,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    prefixIcon: Icon(Icons.sell_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _preco,
                        validator: Validadores.preco,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [MoedaInputFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Preço',
                          prefixText: r'R$ ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _estoque,
                        validator: Validadores.estoque,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _salvar(),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(labelText: 'Estoque'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: BotaoCarregando(
              texto: 'Salvar',
              carregando: widget.salvando,
              aoPressionar: _salvar,
            ),
          ),
        ],
      ),
    );
  }
}
