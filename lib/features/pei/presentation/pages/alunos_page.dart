import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../domain/entities/aluno.dart';
import '../../domain/entities/escola.dart';
import '../../domain/entities/membro_escola.dart';
import '../../domain/repositories/pei_repository.dart';
import '../controllers/alunos_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/escola_controller.dart';
import '../widgets/aluno_form_dialog.dart';
import 'prontuario_page.dart';

class AlunosPage extends StatefulWidget {
  const AlunosPage({
    super.key,
    required this.escola,
    required this.escolaController,
    required this.repository,
    required this.authController,
    this.themeController,
  });

  final Escola escola;
  final EscolaController escolaController;
  final PeiRepository repository;
  final AuthController authController;
  final ThemeController? themeController;

  @override
  State<AlunosPage> createState() => _AlunosPageState();
}

class _AlunosPageState extends State<AlunosPage> {
  late final AlunosController _controller;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AlunosController(widget.repository)..carregarAlunos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _copiarCodigoConvite() async {
    await Clipboard.setData(ClipboardData(text: widget.escola.codigoConvite));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Código de convite "${widget.escola.codigoConvite}" copiado.',
        ),
      ),
    );
  }

  Future<void> _editarNomeEscola() async {
    final novoNome = await showDialog<String>(
      context: context,
      builder: (_) => _EditarEscolaDialog(nomeInicial: widget.escola.nome),
    );

    if (novoNome == null || novoNome == widget.escola.nome) return;

    final ok = await widget.escolaController.atualizarNomeEscola(
      widget.escola.id,
      novoNome,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Nome da escola atualizado para "$novoNome".'
              : (widget.escolaController.errorMessage ??
                    'Erro ao atualizar nome da escola.'),
        ),
      ),
    );
  }

  Future<void> _abrirCadastroAluno() async {
    final result = await showDialog<AlunoFormResult>(
      context: context,
      builder: (_) => const AlunoFormDialog(),
    );
    if (result == null) return;

    final criado = await _controller.criarAluno(
      nome: result.nome,
      turma: result.turma,
      escolaId: widget.escola.id,
      diagnostico: result.diagnostico,
      observacoes: result.observacoes,
    );

    if (!mounted) return;
    if (criado != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aluno "${criado.nome}" cadastrado.')),
      );
    }
  }

  Future<void> _editarAluno(Aluno aluno) async {
    final result = await showDialog<AlunoFormResult>(
      context: context,
      builder: (_) => AlunoFormDialog(alunoInicial: aluno),
    );
    if (result == null) return;

    final atualizado = await _controller.atualizarAluno(
      alunoId: aluno.id,
      nome: result.nome,
      turma: result.turma,
      diagnostico: result.diagnostico,
      observacoes: result.observacoes,
    );

    if (!mounted) return;
    if (atualizado != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dados de "${atualizado.nome}" atualizados.'),
        ),
      );
    }
  }

  Future<void> _confirmarExclusao(Aluno aluno) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir aluno'),
        content: Text(
          'Deseja excluir "${aluno.nome}"? Todas as metas e registros do diário vinculados serão removidos.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    final ok = await _controller.excluirAluno(aluno.id);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aluno "${aluno.nome}" removido.')),
      );
    }
  }

  Future<void> _abrirEquipeEscola() async {
    await showDialog<void>(
      context: context,
      builder: (_) => _EquipeEscolaDialog(
        nomeEscola: widget.escola.nome,
        escolaController: widget.escolaController,
      ),
    );
  }

  void _abrirProntuario(Aluno aluno) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProntuarioPage(
          aluno: aluno,
          repository: widget.repository,
          nomeEscola: widget.escola.nome,
          isCoordenador: widget.escola.papelUsuario == 'coordenador',
          currentUserId: widget.authController.currentUser?.id,
          currentUserEmail: widget.authController.currentUser?.email,
          onAlunoAtualizado: _controller.substituirAlunoLocal,
          themeController: widget.themeController,
        ),
      ),
    );
  }

  Widget _buildTrialBanner(ThemeData theme) {
    final dias = widget.escola.diasRestantesLicenca;
    final isUrgente = dias <= 5;
    final isDark = theme.brightness == Brightness.dark;
    final texto = dias <= 1
        ? 'Período de teste gratuito • Último dia de teste'
        : 'Período de teste gratuito • Restam $dias dias';

    final bgColor = isUrgente
        ? (isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7))
        : (isDark ? AppTheme.emeraldDarkSurface : AppTheme.emeraldTintLight);
    final borderColor = isUrgente
        ? (isDark ? const Color(0xFF92400E) : const Color(0xFFFCD34D))
        : (isDark ? AppTheme.emeraldPrimary : AppTheme.emeraldContainerLight);
    final fgColor = isUrgente
        ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309))
        : (isDark ? AppTheme.emeraldContainerLight : AppTheme.emeraldDeep);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isUrgente ? Icons.schedule_outlined : Icons.verified_outlined,
            size: 18,
            color: fgColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = widget.authController.currentUser?.email;
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(isMobile ? 'Diário PEI' : 'Diário PEI — Alunos'),
        actions: <Widget>[
          if (!isMobile && email != null && email.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text(
                  email,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          if (widget.themeController != null)
            ThemeToggleButton(themeController: widget.themeController!),
          IconButton(
            tooltip: 'Atualizar lista',
            onPressed: _controller.carregarAlunos,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: widget.authController.signOut,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
        bottom: isMobile && email != null && email.isNotEmpty
            ? PreferredSize(
                preferredSize: const Size.fromHeight(22),
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCadastroAluno,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Novo Aluno'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        AppTheme.emeraldDeep,
                        AppTheme.emeraldPrimary,
                      ],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppTheme.emeraldDeep.withValues(alpha: 0.22),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.school_outlined,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                widget.escola.nome,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (widget.escola.papelUsuario == 'coordenador')
                              IconButton(
                                tooltip: 'Editar nome da escola',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                visualDensity: VisualDensity.compact,
                                onPressed: _editarNomeEscola,
                              ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Código: ${widget.escola.codigoConvite}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: _copiarCodigoConvite,
                              icon: const Icon(Icons.copy, size: 15),
                              label: const Text('Copiar código'),
                            ),
                            if (widget.escola.papelUsuario == 'coordenador')
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.45),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: _abrirEquipeEscola,
                                icon: const Icon(
                                  Icons.group_outlined,
                                  size: 15,
                                ),
                                label: const Text('Equipe'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.escola.papelUsuario == 'coordenador' &&
                    widget.escola.isTrial &&
                    widget.escola.isLicencaValida) ...[
                  const SizedBox(height: 10),
                  _buildTrialBanner(theme),
                ],
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: _controller.atualizarBusca,
                  decoration: InputDecoration(
                    hintText: 'Buscar aluno por nome, turma ou adaptação...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) {
                        if (_controller.termoBusca.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return IconButton(
                          tooltip: 'Limpar busca',
                          onPressed: () {
                            _searchController.clear();
                            _controller.atualizarBusca('');
                          },
                          icon: const Icon(Icons.close),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) {
                      if (_controller.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final error = _controller.errorMessage;
                      final alunos = _controller.alunos;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                error,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Expanded(
                            child: alunos.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Icon(
                                          Icons.school_outlined,
                                          size: 56,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _controller.termoBusca.isEmpty
                                              ? 'Nenhum aluno cadastrado ainda.'
                                              : 'Nenhum aluno encontrado para "${_controller.termoBusca}".',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Clique em "Novo Aluno" para iniciar um PEI.',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: alunos.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final aluno = alunos[index];
                                      return Card(
                                        child: ListTile(
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 8,
                                              ),
                                          leading: CircleAvatar(
                                            backgroundColor: theme
                                                .colorScheme.primaryContainer,
                                            foregroundColor: theme
                                                .colorScheme.onPrimaryContainer,
                                            child: Text(
                                              aluno.nome.isNotEmpty
                                                  ? aluno.nome[0].toUpperCase()
                                                  : '?',
                                            ),
                                          ),
                                          title: Text(
                                            aluno.nome,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text('Turma: ${aluno.turma}'),
                                              if (aluno.diagnostico != null &&
                                                  aluno.diagnostico!
                                                      .trim()
                                                      .isNotEmpty)
                                                Text(
                                                  aluno.diagnostico!,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                            ],
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              if (widget.escola.papelUsuario ==
                                                  'coordenador')
                                                IconButton(
                                                  tooltip: 'Editar aluno',
                                                  icon: const Icon(
                                                    Icons.edit_outlined,
                                                  ),
                                                  onPressed: () =>
                                                      _editarAluno(aluno),
                                                ),
                                              IconButton(
                                                tooltip: 'Excluir aluno',
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                ),
                                                onPressed: () =>
                                                    _confirmarExclusao(aluno),
                                              ),
                                              const Icon(Icons.chevron_right),
                                            ],
                                          ),
                                          onTap: () => _abrirProntuario(aluno),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditarEscolaDialog extends StatefulWidget {
  const _EditarEscolaDialog({required this.nomeInicial});

  final String nomeInicial;

  @override
  State<_EditarEscolaDialog> createState() => _EditarEscolaDialogState();
}

class _EditarEscolaDialogState extends State<_EditarEscolaDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.nomeInicial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _salvar() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar nome da escola'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            autofocus: true,
            onFieldSubmitted: (_) => _salvar(),
            decoration: const InputDecoration(
              labelText: 'Nome da escola *',
            ),
            validator: (value) {
              if (value == null || value.trim().length < 3) {
                return 'Informe o nome da escola (mín. 3 caracteres).';
              }
              return null;
            },
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _EquipeEscolaDialog extends StatefulWidget {
  const _EquipeEscolaDialog({
    required this.nomeEscola,
    required this.escolaController,
  });

  final String nomeEscola;
  final EscolaController escolaController;

  @override
  State<_EquipeEscolaDialog> createState() => _EquipeEscolaDialogState();
}

class _EquipeEscolaDialogState extends State<_EquipeEscolaDialog> {
  @override
  void initState() {
    super.initState();
    widget.escolaController.carregarMembros();
  }

  Future<void> _confirmarRemocao(MembroEscola membro) async {
    final rotulo = membro.email ?? 'este professor';
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover professor'),
        content: Text(
          'Deseja remover "$rotulo" da equipe de ${widget.nomeEscola}?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    final ok = await widget.escolaController.removerMembro(membro.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Membro removido da escola.'
              : (widget.escolaController.errorMessage ??
                    'Erro ao remover membro.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Equipe — ${widget.nomeEscola}'),
      content: SizedBox(
        width: 480,
        child: ListenableBuilder(
          listenable: widget.escolaController,
          builder: (context, _) {
            if (widget.escolaController.isLoadingMembros) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final membros = widget.escolaController.membros;
            if (membros.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Nenhum membro encontrado nesta escola.'),
              );
            }

            return ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: membros.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final membro = membros[index];
                  final isCoord = membro.isCoordenador;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: isCoord
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        isCoord
                            ? Icons.admin_panel_settings_outlined
                            : Icons.person_outline,
                        size: 20,
                        color: isCoord
                            ? theme.colorScheme.onPrimaryContainer
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      membro.email != null && membro.email!.isNotEmpty
                          ? membro.email!
                          : 'Usuário sem e-mail',
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(isCoord ? 'Coordenador' : 'Professor'),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                        backgroundColor: isCoord
                            ? theme.colorScheme.primaryContainer
                            : theme.colorScheme.secondaryContainer,
                      ),
                    ),
                    trailing: isCoord
                        ? null
                        : IconButton(
                            tooltip: 'Remover da escola',
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: () => _confirmarRemocao(membro),
                          ),
                  );
                },
              ),
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}
