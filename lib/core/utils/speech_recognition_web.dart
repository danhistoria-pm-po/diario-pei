import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Implementação web usando a Web Speech API do navegador
/// (window.SpeechRecognition / window.webkitSpeechRecognition), em pt-BR.
///
/// O áudio não é enviado para nenhum servidor nosso: o reconhecimento é
/// feito pelo próprio navegador. Nenhum dado sai do app além do texto que
/// o professor revisar e salvar.
class SpeechTranscriberImpl {
  JSObject? _recognition;
  bool _isListening = false;
  String _textoFinalAcumulado = '';

  JSFunction? get _construtor {
    final padrao = globalContext.getProperty('SpeechRecognition'.toJS);
    if (padrao != null && !padrao.isUndefinedOrNull) {
      return padrao as JSFunction;
    }
    final webkit = globalContext.getProperty('webkitSpeechRecognition'.toJS);
    if (webkit != null && !webkit.isUndefinedOrNull) {
      return webkit as JSFunction;
    }
    return null;
  }

  bool get isSupported => _construtor != null;

  bool get isListening => _isListening;

  void start({
    required void Function(String textoFinal, String textoProvisorio) onResult,
    required void Function(String mensagem) onError,
    required void Function() onEnd,
  }) {
    final construtor = _construtor;
    if (construtor == null) {
      onError(
        'Transcrição por voz não disponível neste navegador. '
        'Você pode digitar o relato normalmente.',
      );
      onEnd();
      return;
    }
    if (_isListening) return;

    _textoFinalAcumulado = '';
    final recognition = construtor.callAsConstructor<JSObject>();
    _recognition = recognition;
    recognition.setProperty('lang'.toJS, 'pt-BR'.toJS);
    recognition.setProperty('interimResults'.toJS, true.toJS);
    recognition.setProperty('continuous'.toJS, true.toJS);
    recognition.setProperty('maxAlternatives'.toJS, 1.toJS);

    recognition.setProperty(
      'onresult'.toJS,
      (JSObject evento) {
        final resultados =
            evento.getProperty('results'.toJS) as JSObject?;
        if (resultados == null) return;
        final total =
            (resultados.getProperty('length'.toJS) as JSNumber?)?.toDartInt ??
                0;
        final indiceInicial =
            (evento.getProperty('resultIndex'.toJS) as JSNumber?)
                    ?.toDartInt ??
                0;
        var provisorio = '';
        for (var i = indiceInicial; i < total; i++) {
          final resultado = resultados.getProperty(i.toString().toJS)
              as JSObject?;
          if (resultado == null) continue;
          final alternativa =
              resultado.getProperty('0'.toJS) as JSObject?;
          final transcricao =
              (alternativa?.getProperty('transcript'.toJS) as JSString?)
                      ?.toDart ??
                  '';
          final ehFinal =
              (resultado.getProperty('isFinal'.toJS) as JSBoolean?)
                      ?.toDart ??
                  false;
          if (ehFinal) {
            final trecho = transcricao.trim();
            if (trecho.isNotEmpty) {
              _textoFinalAcumulado = _textoFinalAcumulado.isEmpty
                  ? trecho
                  : '$_textoFinalAcumulado $trecho';
            }
          } else {
            provisorio = transcricao.trim();
          }
        }
        onResult(_textoFinalAcumulado, provisorio);
      }.toJS,
    );

    recognition.setProperty(
      'onerror'.toJS,
      (JSObject evento) {
        final erro =
            (evento.getProperty('error'.toJS) as JSString?)?.toDart ?? '';
        // "aborted" ocorre ao parar manualmente; "no-speech" é só silêncio.
        // Nenhum dos dois deve assustar o professor nem travar o registro.
        if (erro == 'aborted' || erro == 'no-speech') return;
        onError(_mensagemAmigavel(erro));
      }.toJS,
    );

    recognition.setProperty(
      'onend'.toJS,
      (JSObject _) {
        _isListening = false;
        onEnd();
      }.toJS,
    );

    try {
      recognition.callMethod('start'.toJS);
      _isListening = true;
    } catch (_) {
      _isListening = false;
      onError(
        'Não foi possível iniciar o microfone. '
        'Verifique a permissão do navegador ou digite o relato.',
      );
      onEnd();
    }
  }

  void stop() {
    if (!_isListening) return;
    try {
      _recognition?.callMethod('stop'.toJS);
    } catch (_) {
      // Se o navegador já encerrou a escuta, não há o que fazer.
    }
  }

  void dispose() {
    stop();
    _recognition = null;
  }

  String _mensagemAmigavel(String erro) {
    switch (erro) {
      case 'not-allowed':
      case 'service-not-allowed':
        return 'Permissão de microfone negada. Libere o microfone nas '
            'configurações do navegador ou digite o relato.';
      case 'audio-capture':
        return 'Nenhum microfone encontrado neste aparelho. '
            'Você pode digitar o relato normalmente.';
      case 'network':
        return 'Falha de conexão durante a transcrição. '
            'Tente de novo ou digite o relato.';
      case 'language-not-supported':
        return 'Transcrição em português não disponível neste navegador. '
            'Você pode digitar o relato normalmente.';
      default:
        return 'Não foi possível transcrever o áudio. '
            'Tente de novo ou digite o relato.';
    }
  }
}
