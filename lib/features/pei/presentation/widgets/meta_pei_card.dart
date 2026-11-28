import 'package:flutter/material.dart';

import '../../../../core/utils/pei_summary_formatter.dart';
import '../../domain/entities/meta_pei.dart';

class MetaPeiCard extends StatelessWidget {
  const MetaPeiCard({
    super.key,
    required this.meta,
    required this.onStatusChanged,
    required this.onDelete,
  });

  final MetaPei meta;
  final ValueChanged<StatusMetaPei> onStatusChanged;
  final VoidCallback onDelete;

  (Color fg, Color bg) _statusColors(ThemeData theme, StatusMetaPei status) {
    final isDark = theme.brightness == Brightness.dark;
    return switch (status) {
      StatusMetaPei.pendente => isDark
          ? (const Color(0xFFCBD5E1), const Color(0xFF334155))
          : (const Color(0xFF475569), const Color(0xFFF1F5F9)),
      StatusMetaPei.emAndamento => isDark
          ? (const Color(0xFFFBBF24), const Color(0xFF451A03))
          : (const Color(0xFFB45309), const Color(0xFFFEF3C7)),
      StatusMetaPei.atingida => isDark
          ? (const Color(0xFF34D399), const Color(0xFF064E3B))
          : (const Color(0xFF047857), const Color(0xFFD1FAE5)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusFg, statusBg) = _statusColors(theme, meta.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Chip(
                        label: Text(meta.area),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                        backgroundColor:
                            theme.colorScheme.secondaryContainer,
                      ),
                      if (meta.prazo != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.event_outlined,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Prazo: ${PeiSummaryFormatter.formatDateBr(meta.prazo!)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Opções da meta',
                  onSelected: (value) {
                    if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Excluir meta'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              meta.titulo,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (meta.descricao != null && meta.descricao!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                meta.descricao!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    meta.status.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SegmentedButton<StatusMetaPei>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
                      EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    ),
                    textStyle: WidgetStatePropertyAll<TextStyle>(
                      TextStyle(fontSize: 12),
                    ),
                  ),
                  segments: const <ButtonSegment<StatusMetaPei>>[
                    ButtonSegment<StatusMetaPei>(
                      value: StatusMetaPei.pendente,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Pendente',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                    ButtonSegment<StatusMetaPei>(
                      value: StatusMetaPei.emAndamento,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Andamento',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                    ButtonSegment<StatusMetaPei>(
                      value: StatusMetaPei.atingida,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Atingida',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ],
                  selected: <StatusMetaPei>{meta.status},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      onStatusChanged(selection.first);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
