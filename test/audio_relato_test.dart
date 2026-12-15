import 'package:diario_pei/core/utils/speech_recognition.dart';
import 'package:diario_pei/features/pei/presentation/widgets/botao_audio_relato.dart';
import 'package:diario_pei/features/pei/presentation/widgets/registro_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SpeechTranscriber sem Web Speech API informa indisponibilidade', () {
    // Nos testes (plataforma não-web) vale a implementação stub: o
    // registro nunca trava, apenas orienta a digitar normalmente.
    final transcriber = SpeechTranscriber();
    expect(transcriber.isSupported, isFalse);
    expect(transcriber.isListening, isFalse);

    String? erro;
    var encerrou = false;
    transcriber.start(
      onResult: (_, _) {},
      onError: (mensagem) => erro = mensagem,
      onEnd: () => encerrou = true,
    );
    expect(erro, contains('não disponível'));
    expect(encerrou, isTrue);
    transcriber.dispose();
  });

  testWidgets(
    'BotaoAudioRelato sem suporte orienta digitar e não trava',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BotaoAudioRelato(onTrechoTranscrito: (_) {}),
          ),
        ),
      );
      expect(
        find.textContaining('Transcrição por voz não disponível'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RegistroFormDialog mantém relato editável para revisão antes de salvar',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RegistroFormDialog())),
      );
      await tester.pumpAndSettle();

      // Campo do relato continua editável (revisão da transcrição) e o
      // botão Registrar só salva após a ação explícita do professor.
      expect(find.text('Relato pedagógico *'), findsOneWidget);
      expect(find.text('Registrar'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField),
        'Aluno participou da atividade com apoio visual.',
      );
      expect(
        find.text('Aluno participou da atividade com apoio visual.'),
        findsOneWidget,
      );
    },
  );
}
