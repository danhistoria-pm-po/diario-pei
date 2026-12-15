import 'package:flutter/material.dart';

import '../../../../core/utils/pei_summary_formatter.dart';
import '../../domain/entities/registro_diario.dart';
import 'botao_audio_relato.dart';

class RegistroFormResult {
  const RegistroFormResult({
    required this.dataRegistro,
    required this.categoria,
    required this.disciplina,
    required this.descricao,
  });

  final DateTime dataRegistro;
  final String categoria;
  final String disciplina;
  final String descricao;
}

class RegistroFormDialog extends StatefulWidget {
  const RegistroFormDialog({
    super.key,
    this.registroInicial,
  });

  final RegistroDiario? registroInicial;

  @override
  State<RegistroFormDialog> createState() => _RegistroFormDialogState();
}

class _RegistroFormDialogState extends State<RegistroFormDialog> {
  static const List<String> _categorias = <String>[
    'Acompanhamento',
    'Avanço',
    'Adaptação',
    'Interação Social',
    'Família / Reunião',
    'Ocorrência',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descricaoController;

  late DateTime _dataRegistro;
  late String _categoria;
  late String _disciplina;
  late List<String> _disciplinasDisponiveis;
  late List<String> _categoriasDisponiveis;

  bool get _isEditing => widget.registroInicial != null;

  @override
  void initState() {
    super.initState();
    final inicial = widget.registroInicial;
    _descricaoController = TextEditingController(
      text: inicial?.descricao ?? '',
    );
    _dataRegistro = inicial?.dataRegistro ?? DateTime.now();

    final categoriaInicial = inicial?.categoria.trim();
    _categoriasDisponiveis = <String>[
      ..._categorias,
      if (categoriaInicial != null &&
          categoriaInicial.isNotEmpty &&
          !_categorias.contains(categoriaInicial))
        categoriaInicial,
    ];
    _categoria =
        categoriaInicial != null && categoriaInicial.isNotEmpty
            ? categoriaInicial
            : _categorias.first;

    final disciplinaInicial = inicial?.disciplina?.trim();
    _disciplinasDisponiveis = <String>[
      ...kDisciplinasEscolares,
      if (disciplinaInicial != null &&
          disciplinaInicial.isNotEmpty &&
          !kDisciplinasEscolares.contains(disciplinaInicial))
        disciplinaInicial,
    ];
    _disciplina =
        disciplinaInicial != null && disciplinaInicial.isNotEmpty
            ? disciplinaInicial
            : kDisciplinasEscolares.first;
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataRegistro,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      setState(() => _dataRegistro = picked);
    }
  }

  void _inserirTrechoTranscrito(String trecho) {
    // O texto transcrito entra no campo editável do relato para revisão
    // rápida do professor antes de salvar — nunca é salvo direto.
    final atual = _descricaoController.text;
    final separador =
        atual.isEmpty || atual.endsWith(' ') || atual.endsWith('\n')
            ? ''
            : ' ';
    final novoTexto = '$atual$separador$trecho';
    _descricaoController.value = TextEditingValue(
      text: novoTexto,
      selection: TextSelection.collapsed(offset: novoTexto.length),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      RegistroFormResult(
        dataRegistro: _dataRegistro,
        categoria: _categoria,
        disciplina: _disciplina,
        descricao: _descricaoController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar Registro' : 'Novo Registro no Diário'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: _selecionarData,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    'Data: ${PeiSummaryFormatter.formatDateBr(_dataRegistro)}',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _disciplina,
                  decoration: const InputDecoration(
                    labelText: 'Disciplina',
                    prefixIcon: Icon(Icons.menu_book_outlined),
                  ),
                  items: _disciplinasDisponiveis
                      .map(
                        (disciplina) => DropdownMenuItem<String>(
                          value: disciplina,
                          child: Text(disciplina),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _disciplina = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                const Text('Categoria'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _categoriasDisponiveis
                      .map(
                        (cat) => ChoiceChip(
                          label: Text(cat),
                          selected: _categoria == cat,
                          onSelected: (_) => setState(() => _categoria = cat),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 14),
                BotaoAudioRelato(
                  onTrechoTranscrito: _inserirTrechoTranscrito,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descricaoController,
                  decoration: const InputDecoration(
                    labelText: 'Relato pedagógico *',
                    hintText:
                        'Descreva a atividade, mediação realizada e resposta do aluno... '
                        'Ou grave o áudio acima e revise o texto aqui.',
                  ),
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe a descrição do registro.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Salvar alterações' : 'Registrar'),
        ),
      ],
    );
  }
}
