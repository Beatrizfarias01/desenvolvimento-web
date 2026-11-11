import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/domain/entities/importancia.dart';
import 'package:ritmo/domain/entities/tarefa.dart';
import 'package:ritmo/domain/usecases/calcular_metricas.dart';

// Quarta-feira, 11/11/2026. A semana vai de segunda 09/11 a domingo 15/11.
final agora = DateTime(2026, 11, 11, 10);

Tarefa tarefa(
  String id, {
  DateTime? prazo,
  DateTime? concluidaEm,
  int? estimado,
  int? realizado,
}) =>
    Tarefa(
      id: id,
      titulo: id,
      importancia: Importancia.media,
      criadaEm: DateTime(2026, 10, 1),
      prazo: prazo,
      concluida: concluidaEm != null,
      concluidaEm: concluidaEm,
      minutosEstimados: estimado,
      minutosRealizados: realizado,
    );

void main() {
  const calcular = CalcularMetricas(semanasNoHistorico: 3);

  test('inicioDaSemana devolve a segunda-feira à meia-noite', () {
    expect(inicioDaSemana(agora), DateTime(2026, 11, 9));
    expect(inicioDaSemana(DateTime(2026, 11, 9, 0, 0)), DateTime(2026, 11, 9));
    expect(inicioDaSemana(DateTime(2026, 11, 15, 23, 59)), DateTime(2026, 11, 9));
    // Semana que atravessa a virada de mês
    expect(inicioDaSemana(DateTime(2026, 12, 2)), DateTime(2026, 11, 30));
  });

  test('progresso semanal = concluídas / tarefas da semana', () {
    final tarefas = [
      tarefa('vence-na-semana-pendente', prazo: DateTime(2026, 11, 13)),
      tarefa('vence-na-semana-feita',
          prazo: DateTime(2026, 11, 12), concluidaEm: DateTime(2026, 11, 10)),
      tarefa('sem-prazo-feita-na-semana', concluidaEm: DateTime(2026, 11, 9, 8)),
      tarefa('vence-semana-que-vem', prazo: DateTime(2026, 11, 16)),
      tarefa('feita-semana-passada', concluidaEm: DateTime(2026, 11, 8, 23)),
    ];

    final m = calcular(tarefas, agora);
    expect(m.totalDaSemana, 3);
    expect(m.concluidasNaSemana, 2);
    expect(m.progresso, closeTo(2 / 3, 0.0001));
  });

  test('semana sem tarefas tem progresso 0 (sem divisão por zero)', () {
    final m = calcular(const [], agora);
    expect(m.totalDaSemana, 0);
    expect(m.progresso, 0);
  });

  test('histórico conta concluídas por semana em ordem cronológica', () {
    final tarefas = [
      tarefa('a', concluidaEm: DateTime(2026, 10, 27)), // 2 semanas atrás
      tarefa('b', concluidaEm: DateTime(2026, 11, 3)), // semana passada
      tarefa('c', concluidaEm: DateTime(2026, 11, 4)), // semana passada
      tarefa('d', concluidaEm: DateTime(2026, 11, 11)), // esta semana
      tarefa('antiga', concluidaEm: DateTime(2026, 10, 1)), // fora da janela
      tarefa('pendente', prazo: DateTime(2026, 11, 11)),
    ];

    final h = calcular(tarefas, agora).historico;
    expect(h.map((s) => s.inicio), [
      DateTime(2026, 10, 26),
      DateTime(2026, 11, 2),
      DateTime(2026, 11, 9),
    ]);
    expect(h.map((s) => s.concluidas), [1, 2, 1]);
  });

  test('estimado x realizado só soma tarefas com os dois tempos', () {
    final tarefas = [
      tarefa('com-tempos',
          concluidaEm: DateTime(2026, 11, 10), estimado: 60, realizado: 90),
      tarefa('outra',
          concluidaEm: DateTime(2026, 11, 11), estimado: 30, realizado: 20),
      tarefa('sem-realizado', concluidaEm: DateTime(2026, 11, 10), estimado: 45),
    ];

    final semanaAtual = calcular(tarefas, agora).historico.last;
    expect(semanaAtual.concluidas, 3);
    expect(semanaAtual.minutosEstimados, 90);
    expect(semanaAtual.minutosRealizados, 110);
  });
}
