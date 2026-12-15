import 'package:flutter/material.dart';

import '../../../../core/utils/speech_recognition.dart';

/// Botão de lançamento por áudio do Diário de Bordo.
///
/// O professor grava um áudio rápido (celular ou computador), a fala é
/// transcrita no próprio navegador (Web Speech API, pt-BR) e cada trecho
/// final é entregue em [onTrechoTranscrito] para entrar no campo editável
/// do relato — nunca é salvo direto: a revisão rápida antes de salvar é
/// obrigatória, porque nome de aluno e termo técnico podem ser
/// transcritos com erro.
///
/// Em navegadores sem suporte, mostra orientação clara e o registro
/// continua normalmente pela digitação.
class BotaoAudioRelato extends StatefulWidget {
  const BotaoAudioRelato({
    super.key,
    required this.onTrechoTranscrito,
  });

  /// Chamado com cada trecho final transcrito, para ser inserido no
  /// campo editável do relato.
  final void Function(String trecho) onTrechoTranscrito;

  @override
  State<BotaoAudioRelato> createState() => _BotaoAudioRelatoState();
}

class _BotaoAudioRelatoState extends State<BotaoAudioRelato> {
  final SpeechTranscriber _transcriber = SpeechTranscriber();
  bool _gravando = false;
  String _textoProvisorio = '';
  String _ultimoTextoFinal = '';
  String? _mensagemErro;

  @override
  void dispose() {
    _transcriber.dispose();
    super.dispose();
  }

  void _alternarGravacao() {
    if (_gravando) {
      _transcriber.stop();
      return;
    }
    setState(() {
      _mensagemErro = null;
      _textoProvisorio = '';
      _ultimoTextoFinal = '';
    });
    _transcriber.start(
      onResult: (textoFinal, textoProvisorio) {
        if (!mounted) return;
        // Entrega só o trecho novo desde o último resultado final, para
        // não duplicar texto no campo do relato.
        if (textoFinal.length > _ultimoTextoFinal.length) {
          final trechoNovo =
              textoFinal.substring(_ultimoTextoFinal.length).trim();
          _ultimoTextoFinal = textoFinal;
          if (trechoNovo.isNotEmpty) {
            // A transcrição costuma vir com a primeira letra minúscula;
            // cada trecho novo começa uma frase, então capitaliza.
            widget.onTrechoTranscrito(
              trechoNovo[0].toUpperCase() + trechoNovo.substring(1),
            );
          }
        }
        setState(() => _textoProvisorio = textoProvisorio);
      },
      onError: (mensagem) {
        if (!mounted) return;
        setState(() => _mensagemErro = mensagem);
      },
      onEnd: () {
        if (!mounted) return;
        setState(() {
          _gravando = false;
          _textoProvisorio = '';
        });
      },
    );
    // O estado "gravando" só liga se o navegador aceitou iniciar a escuta.
    if (_transcriber.isListening) {
      setState(() => _gravando = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!_transcriber.isSupported) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.mic_off_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Transcrição por voz não disponível neste navegador. '
                  'Digite o relato normalmente.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.tonalIcon(
          onPressed: _alternarGravacao,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: _gravando
                ? theme.colorScheme.errorContainer
                : null,
            foregroundColor: _gravando
                ? theme.colorScheme.onErrorContainer
                : null,
          ),
          icon: Icon(_gravando ? Icons.stop_circle_outlined : Icons.mic),
          label: Text(
            _gravando
                ? 'Gravando... toque para parar'
                : 'Gravar áudio do relato',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        if (_gravando && _textoProvisorio.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            '“$_textoProvisorio”',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (_mensagemErro != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _mensagemErro!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          'O áudio é transcrito no seu navegador e não é enviado para '
          'nenhum servidor. Revise o texto antes de salvar.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
