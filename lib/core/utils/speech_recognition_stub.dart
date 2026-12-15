/// Implementação para plataformas sem Web Speech API (ex.: testes e
/// builds não-web). Nunca trava o registro: apenas informa que a
/// transcrição por voz não está disponível.
class SpeechTranscriberImpl {
  bool get isSupported => false;
  bool get isListening => false;

  void start({
    required void Function(String textoFinal, String textoProvisorio) onResult,
    required void Function(String mensagem) onError,
    required void Function() onEnd,
  }) {
    onError(
      'Transcrição por voz não disponível neste navegador. '
      'Você pode digitar o relato normalmente.',
    );
    onEnd();
  }

  void stop() {}

  void dispose() {}
}
