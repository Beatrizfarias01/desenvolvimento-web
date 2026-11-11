import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/domain/entities/importancia.dart';
import 'package:ritmo/domain/entities/quadrante.dart';
import 'package:ritmo/domain/entities/tarefa.dart';
import 'package:ritmo/domain/usecases/priorizador_de_tarefas.dart';

// "Agora" fixo: quarta-feira, 11/11/2026, 10h. Fixar a data deixa os
// testes determinísticos, independentemente do dia em que rodarem.
final agora = DateTime(2026, 11, 11, 10);

Tarefa tarefa(
  String titulo, {
  Importancia importancia = Importancia.media,
  int? prazoEmDias,
  bool concluida = false,
  DateTime? concluidaEm,
}) =>
    Tarefa(
      id: titulo,
      titulo: titulo,
      importancia: importancia,
      criadaEm: DateTime(2026, 11, 1),
      prazo: prazoEmDias == null
          ? null
          : DateTime(agora.year, agora.month, agora.day + prazoEmDias, 18),
      concluida: concluida,
      concluidaEm: concluidaEm,
    );

void main() {
  const priorizador = PriorizadorDeTarefas();

  group('diasAtePrazo', () {
    test('conta dias de calendário, ignorando a hora', () {
      // Prazo hoje às 18h, agora são 10h: ainda é "hoje" (0 dias).
      expect(priorizador.diasAtePrazo(tarefa('a', prazoEmDias: 0), agora), 0);
      expect(priorizador.diasAtePrazo(tarefa('b', prazoEmDias: 1), agora), 1);
    });

    test('é negativo para tarefas atrasadas', () {
      expect(priorizador.diasAtePrazo(tarefa('a', prazoEmDias: -2), agora), -2);
    });

    test('é null quando não há prazo', () {
      expect(priorizador.diasAtePrazo(tarefa('a'), agora), isNull);
    });

    test('atravessa a virada de mês corretamente', () {
      final fimDoMes = DateTime(2026, 11, 30, 23);
      final t = Tarefa(
        id: 'x',
        titulo: 'x',
        importancia: Importancia.alta,
        criadaEm: fimDoMes,
        prazo: DateTime(2026, 12, 2, 8),
      );
      expect(priorizador.diasAtePrazo(t, fimDoMes), 2);
    });
  });

  group('quadrante (matriz de Covey)', () {
    test('prazo próximo + importância alta => Fazer agora (Q1)', () {
      final t = tarefa('provas', importancia: Importancia.alta, prazoEmDias: 1);
      expect(priorizador.quadrante(t, agora), Quadrante.fazerAgora);
    });

    test('tarefa atrasada e importante continua em Q1', () {
      final t = tarefa('notas', importancia: Importancia.alta, prazoEmDias: -3);
      expect(priorizador.quadrante(t, agora), Quadrante.fazerAgora);
    });

    test('importante com prazo distante => Planejar (Q2)', () {
      final t = tarefa('aula', importancia: Importancia.alta, prazoEmDias: 10);
      expect(priorizador.quadrante(t, agora), Quadrante.planejar);
    });

    test('importante sem prazo => Planejar (Q2)', () {
      final t = tarefa('formação', importancia: Importancia.media);
      expect(priorizador.quadrante(t, agora), Quadrante.planejar);
    });

    test('urgente mas importância baixa => Delegar (Q3)', () {
      final t = tarefa('planilha', importancia: Importancia.baixa, prazoEmDias: 0);
      expect(priorizador.quadrante(t, agora), Quadrante.delegar);
    });

    test('nem urgente nem importante => Reavaliar (Q4)', () {
      final t = tarefa('drive', importancia: Importancia.baixa, prazoEmDias: 20);
      expect(priorizador.quadrante(t, agora), Quadrante.reavaliar);
    });

    test('limite de urgência: 3 dias é urgente, 4 dias não é', () {
      final tres = tarefa('3', importancia: Importancia.alta, prazoEmDias: 3);
      final quatro = tarefa('4', importancia: Importancia.alta, prazoEmDias: 4);
      expect(priorizador.quadrante(tres, agora), Quadrante.fazerAgora);
      expect(priorizador.quadrante(quatro, agora), Quadrante.planejar);
    });
  });

  group('pontuacao', () {
    test('importância alta vencendo hoje recebe a nota máxima', () {
      final t = tarefa('a', importancia: Importancia.alta, prazoEmDias: 0);
      expect(priorizador.pontuacao(t, agora), 100);
    });

    test('importância baixa sem prazo recebe a nota mínima', () {
      final t = tarefa('a', importancia: Importancia.baixa);
      expect(priorizador.pontuacao(t, agora), 16);
    });

    test('quanto mais perto o prazo, maior a pontuação', () {
      final notas = [14, 7, 3, 1, 0]
          .map((d) => priorizador.pontuacao(
              tarefa('t$d', importancia: Importancia.media, prazoEmDias: d),
              agora))
          .toList();
      for (var i = 1; i < notas.length; i++) {
        expect(notas[i], greaterThan(notas[i - 1]));
      }
    });

    test('fica sempre entre 0 e 100', () {
      for (final imp in Importancia.values) {
        for (final dias in [null, -30, -1, 0, 1, 2, 5, 10, 60]) {
          final p = priorizador.pontuacao(
              tarefa('t', importancia: imp, prazoEmDias: dias), agora);
          expect(p, inInclusiveRange(0, 100));
        }
      }
    });
  });

  group('ordenar', () {
    test('segue a ordem Q1, Q2, Q3, Q4 e deixa concluídas no fim', () {
      final q4 = tarefa('q4', importancia: Importancia.baixa);
      final q3 = tarefa('q3', importancia: Importancia.baixa, prazoEmDias: 1);
      final q2 = tarefa('q2', importancia: Importancia.alta, prazoEmDias: 9);
      final q1 = tarefa('q1', importancia: Importancia.alta, prazoEmDias: 1);
      final feita = tarefa('feita',
          importancia: Importancia.alta,
          prazoEmDias: 0,
          concluida: true,
          concluidaEm: agora);

      final ordem =
          priorizador.ordenar([q4, feita, q3, q2, q1], agora).map((t) => t.id);
      expect(ordem, ['q1', 'q2', 'q3', 'q4', 'feita']);
    });

    test('dentro de Q1, a de maior pontuação vem primeiro', () {
      final media2dias =
          tarefa('comunicado', importancia: Importancia.media, prazoEmDias: 2);
      final altaHoje =
          tarefa('notas', importancia: Importancia.alta, prazoEmDias: 0);
      final alta1dia =
          tarefa('provas', importancia: Importancia.alta, prazoEmDias: 1);

      final ordem = priorizador
          .ordenar([media2dias, alta1dia, altaHoje], agora)
          .map((t) => t.id);
      expect(ordem, ['notas', 'provas', 'comunicado']);
    });

    test('concluir uma tarefa a tira da frente da fila', () {
      final a = tarefa('a', importancia: Importancia.alta, prazoEmDias: 0);
      final b = tarefa('b', importancia: Importancia.media, prazoEmDias: 5);
      expect(priorizador.ordenar([a, b], agora).first.id, 'a');

      final aConcluida = a.concluir(agora);
      final depois = priorizador.ordenar([aConcluida, b], agora);
      expect(depois.map((t) => t.id), ['b', 'a']);
    });

    test('não altera a lista original', () {
      final lista = [
        tarefa('x', importancia: Importancia.baixa),
        tarefa('y', importancia: Importancia.alta, prazoEmDias: 0),
      ];
      priorizador.ordenar(lista, agora);
      expect(lista.first.id, 'x');
    });
  });

  group('motivo', () {
    test('explica a prioridade em linguagem de interface', () {
      expect(
        priorizador.motivo(
            tarefa('a', importancia: Importancia.alta, prazoEmDias: 1), agora),
        'Vence amanhã · impacto alto',
      );
      expect(
        priorizador.motivo(
            tarefa('a', importancia: Importancia.media, prazoEmDias: -1), agora),
        'Atrasada há 1 dia · impacto médio',
      );
      expect(
        priorizador.motivo(tarefa('a', importancia: Importancia.baixa), agora),
        'Sem prazo · impacto baixo',
      );
    });
  });
}
