import 'speech_recognition_stub.dart'
    if (dart.library.js_interop) 'speech_recognition_web.dart'
    as platform;

/// Transcrição de fala para texto usando a Web Speech API do navegador
/// (SpeechRecognition, pt-BR). Gratuita, sem chave de API e sem custo por
/// uso. O áudio não é enviado para nenhum servidor nosso: o reconhecimento
/// acontece no próprio navegador do professor.
///
/// Em navegadores sem suporte, [isSupported] é `false` e a interface deve
/// orientar o professor a digitar normalmente — o registro nunca trava.
class SpeechTranscriber {
  SpeechTranscriber() : _impl = platform.SpeechTranscriberImpl();

  final platform.SpeechTranscriberImpl _impl;

  bool get isSupported => _impl.isSupported;
  bool get isListening => _impl.isListening;

  /// Inicia a escuta. [onResult] recebe o texto final acumulado desta
  /// sessão e o trecho provisório (interim) ainda em reconhecimento.
  /// [onError] recebe uma mensagem amigável em pt-BR.
  /// [onEnd] é chamado quando a escuta termina (parada manual ou silêncio).
  void start({
    required void Function(String textoFinal, String textoProvisorio) onResult,
    required void Function(String mensagem) onError,
    required void Function() onEnd,
  }) {
    _impl.start(onResult: onResult, onError: onError, onEnd: onEnd);
  }

  void stop() => _impl.stop();

  void dispose() => _impl.dispose();
}
