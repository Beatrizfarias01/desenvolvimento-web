// Testes de integração da interface: sobem o app inteiro (telas + estado +
// domínio + repositórios em memória) e simulam o uso real, como um professor
// faria na demonstração.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/app/ritmo_app.dart';
import 'package:ritmo/data/memoria/dados_de_exemplo.dart';
import 'package:ritmo/data/memoria/repositorios_em_memoria.dart';
import 'package:ritmo/state/providers.dart';

// Quarta-feira, 11/11/2026, 7h (antes da primeira aula do dia).
final agora = DateTime(2026, 11, 11, 7);

Widget appDeTeste({bool comDadosDeExemplo = true}) => ProviderScope(
      overrides: [
        relogioProvider.overrideWithValue(() => agora),
        tarefaRepositoryProvider.overrideWithValue(TarefaRepositoryEmMemoria(
            comDadosDeExemplo ? tarefasDeExemplo(agora) : const [])),
        eventoRepositoryProvider.overrideWithValue(EventoRepositoryEmMemoria(
            comDadosDeExemplo ? eventosDeExemplo(agora) : const [])),
      ],
      child: const RitmoApp(),
    );

Future<void> entrarComContaDemo(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('campo-email')), emailDemo);
  await tester.enterText(find.byKey(const Key('campo-senha')), senhaDemo);
  await tester.tap(find.byKey(const Key('botao-entrar')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    // Tela de celular (390 x 844), o caso de uso principal.
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..physicalSize = const Size(390 * 3, 844 * 3)
      ..devicePixelRatio = 3;
  });

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.instance;
    binding.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  group('Login', () {
    testWidgets('bloqueia envio com campos inválidos', (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('campo-email')), 'professora');
      await tester.enterText(find.byKey(const Key('campo-senha')), '123');
      await tester.tap(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();

      expect(find.text('E-mail inválido.'), findsOneWidget);
      expect(find.text('A senha precisa ter pelo menos 6 caracteres.'),
          findsOneWidget);
      expect(find.text('Para fazer primeiro'), findsNothing);
    });

    testWidgets('mostra erro com senha incorreta', (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('campo-email')), emailDemo);
      await tester.enterText(find.byKey(const Key('campo-senha')), 'errada123');
      await tester.tap(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();

      expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
    });

    testWidgets('login correto abre o Dashboard', (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      expect(find.text('Olá, Ana'), findsOneWidget);
      expect(find.text('Para fazer primeiro'), findsOneWidget);
      expect(find.text('Próximo compromisso'), findsOneWidget);
      expect(find.text('Progresso da semana'), findsOneWidget);
    });

    testWidgets('cadastro cria conta e já entra no app', (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ainda não tenho conta'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campo-nome')), 'Carlos Lima');
      await tester.enterText(
          find.byKey(const Key('campo-email')), 'carlos@escola.edu.br');
      await tester.enterText(find.byKey(const Key('campo-senha')), 'segura123');
      await tester.tap(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();

      expect(find.text('Olá, Carlos'), findsOneWidget);
    });
  });

  group('Dashboard', () {
    testWidgets('mostra primeiro a tarefa mais prioritária', (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      // "Lançar notas" vence hoje e tem importância alta: nota máxima.
      final primeira = tester.getTopLeft(find.text('Lançar notas da AV1 no AVA'));
      final segunda = tester.getTopLeft(find.text('Corrigir provas'));
      expect(primeira.dy, lessThan(segunda.dy));

      // Próximo compromisso às 7h é a aula das 8h.
      expect(find.text('Aula — Turma B'), findsOneWidget);
    });

    testWidgets('sem dados, exibe mensagens de estado vazio', (tester) async {
      await tester.pumpWidget(appDeTeste(comDadosDeExemplo: false));
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      expect(find.text('Nenhuma tarefa pendente. Bom descanso!'), findsOneWidget);
      expect(find.text('Nenhum compromisso agendado.'), findsOneWidget);
      expect(find.text('Nenhuma tarefa com prazo nesta semana.'), findsOneWidget);
    });
  });

  group('Tarefas', () {
    testWidgets('criar tarefa: validação e aparição na lista', (tester) async {
      await tester.pumpWidget(appDeTeste(comDadosDeExemplo: false));
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      await tester.tap(find.byKey(const Key('botao-nova-tarefa')));
      await tester.pumpAndSettle();

      // Título vazio não pode ser salvo.
      await tester.tap(find.byKey(const Key('botao-salvar-tarefa')));
      await tester.pumpAndSettle();
      expect(find.text('Dê um título.'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('campo-titulo')), '  Revisar   plano de aula ');
      await tester.tap(find.text('Alta'));
      await tester.tap(find.byKey(const Key('botao-salvar-tarefa')));
      await tester.pumpAndSettle();

      // Voltou ao Dashboard, com o texto já sanitizado (espaços extras removidos).
      expect(find.text('Revisar plano de aula'), findsOneWidget);
      expect(find.text('Nenhuma tarefa pendente. Bom descanso!'), findsNothing);
    });

    testWidgets('concluir tarefa atualiza o progresso em tempo real',
        (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      LinearProgressIndicator barra() => tester.widget(
          find.byKey(const Key('progresso-semanal')));
      final antes = barra().value!;

      // Marca "Lançar notas" como concluída e informa 35 minutos.
      final cartao = find.ancestor(
          of: find.text('Lançar notas da AV1 no AVA'),
          matching: find.byType(Card));
      await tester.tap(find.descendant(of: cartao, matching: find.byType(Checkbox)));
      await tester.pumpAndSettle();
      expect(find.text('Tarefa concluída!'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('campo-tempo-realizado')), '35');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      // A tarefa saiu da lista de prioridades e a barra avançou,
      // sem recarregar a tela (fluxo contínuo via Stream).
      expect(find.text('Lançar notas da AV1 no AVA'), findsNothing);
      expect(barra().value!, greaterThan(antes));
    });

    testWidgets('lista agrupa pelos quadrantes e filtra por turma',
        (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      await tester.tap(find.text('Tarefas').last);
      await tester.pumpAndSettle();

      expect(find.textContaining('Urgente e importante'), findsOneWidget);
      expect(find.text('Lançar notas da AV1 no AVA'), findsOneWidget);
      expect(find.text('Enviar comunicado sobre a feira de ciências'),
          findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Turma A'));
      await tester.pumpAndSettle();

      // Só sobram tarefas da Turma A: "Corrigir provas" (Q1) e
      // "Planejar aula 12" (Q2).
      expect(find.text('Corrigir provas'), findsOneWidget);
      expect(find.text('Planejar aula 12 — Funções'), findsOneWidget);
      expect(find.text('Lançar notas da AV1 no AVA'), findsNothing);
      expect(find.text('Enviar comunicado sobre a feira de ciências'),
          findsNothing);
    });

    testWidgets('excluir pede confirmação antes de remover', (tester) async {
      await tester.pumpWidget(appDeTeste());
      await tester.pumpAndSettle();
      await entrarComContaDemo(tester);

      await tester.tap(find.text('Corrigir provas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Excluir'));
      await tester.pumpAndSettle();
      expect(find.text('Excluir tarefa?'), findsOneWidget);

      // Cancelar mantém a tarefa.
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Editar tarefa'), findsOneWidget);

      // Confirmar remove.
      await tester.tap(find.byTooltip('Excluir'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();
      expect(find.text('Corrigir provas'), findsNothing);
    });
  });

  testWidgets('sair da conta volta para o login', (tester) async {
    await tester.pumpWidget(appDeTeste());
    await tester.pumpAndSettle();
    await entrarComContaDemo(tester);

    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sair'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('botao-entrar')), findsOneWidget);
  });

  testWidgets('em tela larga usa menu lateral em vez da barra inferior',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(appDeTeste());
    await tester.pumpAndSettle();
    await entrarComContaDemo(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
