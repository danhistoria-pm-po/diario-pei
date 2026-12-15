# Lançamento por áudio no Diário de Bordo (Prioridade 1)

Implementado localmente em 15/12/2026 — **não publicado**. Publicar exige
aprovação do Danny (push no repo `danhistoria-pm-po/diario-pei` dispara o
deploy no Vercel).

## O que mudou
- `lib/core/utils/speech_recognition.dart` — fachada da transcrição.
- `lib/core/utils/speech_recognition_web.dart` — Web Speech API do
  navegador (`SpeechRecognition`/`webkitSpeechRecognition`), pt-BR,
  resultados provisórios + finais, erros traduzidos para mensagens
  amigáveis. Sem chave de API e sem custo por uso.
- `lib/core/utils/speech_recognition_stub.dart` — plataformas sem suporte:
  informa a indisponibilidade e nunca trava o registro.
- `lib/features/pei/presentation/widgets/botao_audio_relato.dart` — botão
  grande "Gravar áudio do relato" (52px, pensado para celular), estado
  "Gravando... toque para parar", prévia do trecho provisório e linha de
  privacidade na UI.
- `lib/features/pei/presentation/widgets/registro_form_dialog.dart` —
  botão acima do campo "Relato pedagógico"; cada trecho transcrito entra
  no campo **editável** para revisão rápida antes de salvar (nunca salva
  direto da transcrição). O formulário real tem um único campo de texto
  livre (data, disciplina, categoria e relato), então o áudio alimenta o
  relato — nenhum campo novo foi inventado.
- `test/audio_relato_test.dart` — testes do fallback sem suporte e do
  campo editável de revisão.

## Privacidade / LGPD
O áudio não é enviado para nenhum servidor nosso: o reconhecimento é
feito pelo próprio navegador do professor. Só o texto revisado e salvo
pelo professor entra no registro. Isso está escrito na UI, abaixo do botão.

## Como testar
1. `flutter pub get`
2. `flutter test` (inclui `test/audio_relato_test.dart`)
3. `flutter run -d chrome` — abrir um aluno → Diário → Novo Registro →
   "Gravar áudio do relato", permitir o microfone, falar, parar, revisar
   o texto no campo e só então Registrar.
4. Testar também num navegador sem suporte (ex.: Firefox) para ver a
   orientação de digitar normalmente, e no Chrome do Android.

Observação: a Web Speech API funciona no Chrome/Edge (desktop e Android).
No Safari/iOS o suporte é limitado; nesses casos aparece a orientação de
digitar, sem travar o registro.

## Pendência desta entrega
O ambiente de desenvolvimento usado não tinha Flutter/Dart instalado e a
instalação do SDK ficou aguardando aprovação, então `flutter test` /
`flutter build web` **ainda não foram executados**. Rodar os dois comandos
acima antes do push.
