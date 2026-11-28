import 'package:flutter/material.dart';

import '../../domain/entities/aluno.dart';

class AlunoFormResult {
  const AlunoFormResult({
    required this.nome,
    required this.turma,
    this.diagnostico,
    this.observacoes,
  });

  final String nome;
  final String turma;
  final String? diagnostico;
  final String? observacoes;
}

class AlunoFormDialog extends StatefulWidget {
  const AlunoFormDialog({
    super.key,
    this.alunoInicial,
  });

  final Aluno? alunoInicial;

  @override
  State<AlunoFormDialog> createState() => _AlunoFormDialogState();
}

class _AlunoFormDialogState extends State<AlunoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late final TextEditingController _turmaController;
  late final TextEditingController _diagnosticoController;
  late final TextEditingController _observacoesController;

  bool get _isEditing => widget.alunoInicial != null;

  @override
  void initState() {
    super.initState();
    final aluno = widget.alunoInicial;
    _nomeController = TextEditingController(text: aluno?.nome ?? '');
    _turmaController = TextEditingController(text: aluno?.turma ?? '');
    _diagnosticoController = TextEditingController(
      text: aluno?.diagnostico ?? '',
    );
    _observacoesController = TextEditingController(
      text: aluno?.observacoes ?? '',
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _turmaController.dispose();
    _diagnosticoController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      AlunoFormResult(
        nome: _nomeController.text.trim(),
        turma: _turmaController.text.trim(),
        diagnostico: _diagnosticoController.text.trim(),
        observacoes: _observacoesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar Aluno' : 'Novo Aluno'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome / Matrícula *',
                    hintText: 'Ex.: Lucas M. (ou matrícula)',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o nome ou identificação do aluno.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _turmaController,
                  decoration: const InputDecoration(
                    labelText: 'Turma / Série *',
                    hintText: 'Ex.: 4º Ano B - Manhã',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe a turma.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _diagnosticoController,
                  decoration: const InputDecoration(
                    labelText: 'Perfil de adaptação / Necessidade educacional',
                    hintText:
                        'Opcional (ex.: tempo extra, enunciados curtos, apoio visual)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _observacoesController,
                  decoration: const InputDecoration(
                    labelText: 'Adaptações e observações pedagógicas',
                    hintText: 'Estratégias, interesses e apoios importantes...',
                  ),
                  maxLines: 3,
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
          child: Text(_isEditing ? 'Salvar alterações' : 'Salvar'),
        ),
      ],
    );
  }
}
