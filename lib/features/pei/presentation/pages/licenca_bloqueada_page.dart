import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../domain/entities/escola.dart';
import '../controllers/auth_controller.dart';
import '../controllers/escola_controller.dart';

class LicencaBloqueadaPage extends StatelessWidget {
  const LicencaBloqueadaPage({
    super.key,
    required this.escola,
    required this.escolaController,
    required this.authController,
    this.themeController,
  });

  static const String _contatoEmail = 'dan.historia@gmail.com';

  final Escola escola;
  final EscolaController escolaController;
  final AuthController authController;
  final ThemeController? themeController;

  Future<void> _copiarContato(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _contatoEmail));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Contato "$_contatoEmail" copiado para a área de transferência.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isTrial = escola.isTrial;
    final titulo = isTrial
        ? 'Período de teste encerrado'
        : 'Licença temporariamente suspensa';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const <Color>[
                    AppTheme.emeraldDarkSurface,
                    AppTheme.slate900,
                  ]
                : const <Color>[
                    AppTheme.emeraldTintLight,
                    AppTheme.slate50,
                  ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              if (themeController != null)
                Positioned(
                  top: 8,
                  right: 12,
                  child: ThemeToggleButton(themeController: themeController!),
                ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: ListenableBuilder(
                          listenable: escolaController,
                          builder: (context, _) {
                            final isLoading = escolaController.isLoading;

                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Center(
                                  child: Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      color: isDark
                                          ? AppTheme.emeraldDarkSurface
                                          : AppTheme.emeraldContainerLight,
                                    ),
                                    child: Icon(
                                      isTrial
                                          ? Icons.lock_clock_outlined
                                          : Icons.verified_user_outlined,
                                      size: 34,
                                      color: isDark
                                          ? AppTheme.emeraldBright
                                          : AppTheme.emeraldPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme
                                          .colorScheme
                                          .surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      escola.nome,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  titulo,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Os dados e prontuários da sua escola continuam 100% preservados e protegidos conforme a LGPD. Para ativar ou renovar a licença do Diário PEI, entre em contato com nossa equipe.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: theme.colorScheme.outlineVariant,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'Contato para ativação',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Danny Bustamante — Prisma Digital',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: SelectableText(
                                              _contatoEmail,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: () =>
                                                _copiarContato(context),
                                            icon: const Icon(
                                              Icons.copy_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Copiar contato'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 22),
                                FilledButton.icon(
                                  onPressed: isLoading
                                      ? null
                                      : escolaController.carregarEscolaAtual,
                                  icon: isLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.refresh, size: 18),
                                  label: const Text('Verificar liberação'),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: isLoading
                                      ? null
                                      : authController.signOut,
                                  icon: const Icon(Icons.logout, size: 18),
                                  label: const Text('Sair'),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
