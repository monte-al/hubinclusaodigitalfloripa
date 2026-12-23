import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/organizacao_model.dart';
import '../services/organizacao_service.dart';
import '../utils/cnpj_validator.dart';
import '../widgets/equipamento_selector.dart';

/// Abre o formulário de cadastro em uma janela modal sobre o site escurecido.
Future<void> showCadastroModal(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    builder: (context) => const Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Color(0xFFF5F7FA),
      clipBehavior: Clip.antiAlias,
      child: CadastroScreen(),
    ),
  );
}

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = OrganizacaoService();

  String _tipo = 'ONG';
  List<String> _equipamentosSelecionados = [];
  String? _equipamentosError;
  String? _submitError;
  bool _isSaving = false;

  final _razaoSocialController = TextEditingController();
  final _nomeFantasiaController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _ruaController = TextEditingController();
  final _numeroController = TextEditingController();
  final _complementoController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController(text: 'Florianópolis');
  final _estadoController = TextEditingController(text: 'SC');
  final _siteController = TextEditingController();
  final _instagramController = TextEditingController();
  final _descricaoController = TextEditingController();

  @override
  void dispose() {
    _razaoSocialController.dispose();
    _nomeFantasiaController.dispose();
    _cnpjController.dispose();
    _telefoneController.dispose();
    _ruaController.dispose();
    _numeroController.dispose();
    _complementoController.dispose();
    _bairroController.dispose();
    _cidadeController.dispose();
    _estadoController.dispose();
    _siteController.dispose();
    _instagramController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitError = null;
      _equipamentosError = _equipamentosSelecionados.isEmpty
          ? 'Selecione pelo menos um equipamento.'
          : null;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || _equipamentosError != null) return;

    setState(() => _isSaving = true);

    try {
      final org = OrganizacaoModel(
        tipo: _tipo,
        razaoSocial: _razaoSocialController.text,
        nomeFantasia: _nomeFantasiaController.text,
        cnpj: _cnpjController.text,
        telefone: _telefoneController.text,
        endereco: EnderecoModel(
          rua: _ruaController.text,
          numero: _numeroController.text,
          complemento: _complementoController.text,
          bairro: _bairroController.text,
          cidade: _cidadeController.text,
          estado: _estadoController.text,
        ),
        links: LinksModel(
          site: _siteController.text,
          instagram: _instagramController.text,
        ),
        equipamentos: _equipamentosSelecionados,
        descricaoCurta: _descricaoController.text,
      );

      await _service.cadastrarOrganizacao(org);

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastro realizado com sucesso no mural!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on OrganizacaoException catch (e) {
      setState(() => _submitError = e.message);
    } catch (_) {
      setState(() {
        _submitError = 'Não foi possível salvar o cadastro. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe $label.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680, maxHeight: 760),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
            color: Theme.of(context).colorScheme.primary,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Cadastrar ONG ou Empresa',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar formulário',
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Qual é o tipo da organização?',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'ONG',
                          label: Text('ONG (Preciso receber)'),
                          icon: Icon(Icons.volunteer_activism_outlined),
                        ),
                        ButtonSegment(
                          value: 'EMPRESA',
                          label: Text('Empresa (Quero doar)'),
                          icon: Icon(Icons.business_outlined),
                        ),
                      ],
                      selected: {_tipo},
                      onSelectionChanged: (values) {
                        setState(() => _tipo = values.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nomeFantasiaController,
                      decoration: const InputDecoration(
                        labelText: 'Nome Fantasia / Sigla *',
                      ),
                      validator: (v) => _requiredField(v, 'o nome fantasia'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _razaoSocialController,
                      decoration: const InputDecoration(
                        labelText: 'Razão Social *',
                      ),
                      validator: (v) => _requiredField(v, 'a razão social'),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 300,
                          child: TextFormField(
                            controller: _cnpjController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9./-]'),
                              ),
                              LengthLimitingTextInputFormatter(18),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'CNPJ *',
                              hintText: 'Somente números ou com pontuação',
                            ),
                            validator: CnpjValidator.formValidator,
                          ),
                        ),
                        SizedBox(
                          width: 300,
                          child: TextFormField(
                            controller: _telefoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9()\-\s+]'),
                              ),
                              LengthLimitingTextInputFormatter(20),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Telefone / WhatsApp *',
                              hintText: '(48) 99999-9999',
                            ),
                            validator: (v) => _requiredField(v, 'o telefone'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _tipo == 'ONG'
                          ? 'Equipamentos que precisa receber *'
                          : 'Equipamentos disponíveis para doação *',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    EquipamentoSelector(
                      selected: _equipamentosSelecionados,
                      errorText: _equipamentosError,
                      onChanged: (list) {
                        setState(() {
                          _equipamentosSelecionados = list;
                          if (list.isNotEmpty) _equipamentosError = null;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Endereço',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _ruaController,
                      decoration: const InputDecoration(
                        labelText: 'Rua / Avenida *',
                      ),
                      validator: (v) => _requiredField(v, 'a rua'),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 140,
                          child: TextFormField(
                            controller: _numeroController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Número *',
                            ),
                            validator: (v) => _requiredField(v, 'o número'),
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: TextFormField(
                            controller: _complementoController,
                            decoration: const InputDecoration(
                              labelText: 'Complemento (opcional)',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 240,
                          child: TextFormField(
                            controller: _bairroController,
                            decoration: const InputDecoration(
                              labelText: 'Bairro *',
                            ),
                            validator: (v) => _requiredField(v, 'o bairro'),
                          ),
                        ),
                        SizedBox(
                          width: 240,
                          child: TextFormField(
                            controller: _cidadeController,
                            decoration: const InputDecoration(
                              labelText: 'Cidade *',
                            ),
                            validator: (v) => _requiredField(v, 'a cidade'),
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: TextFormField(
                            controller: _estadoController,
                            maxLength: 2,
                            textCapitalization: TextCapitalization.characters,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z]'),
                              ),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'UF *',
                              counterText: '',
                            ),
                            validator: (v) => _requiredField(v, 'a UF'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Links e observação (opcional)',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 300,
                          child: TextFormField(
                            controller: _instagramController,
                            decoration: const InputDecoration(
                              labelText: 'Instagram',
                              hintText: '@suaorganizacao',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 300,
                          child: TextFormField(
                            controller: _siteController,
                            decoration: const InputDecoration(
                              labelText: 'Site',
                              hintText: 'https://...',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descricaoController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Descrição curta',
                        hintText:
                            'Ex.: Equipamentos para sala de inclusão digital.',
                      ),
                    ),
                    if (_submitError != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _submitError!,
                          style: const TextStyle(color: Color(0xFF991B1B)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: const Text('Cancelar'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: _isSaving ? null : _submit,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check),
                          label: Text(
                            _isSaving ? 'Salvando...' : 'Publicar no mural',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
