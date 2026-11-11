import '../../domain/entities/evento_de_calendario.dart';
import '../../domain/entities/importancia.dart';
import '../../domain/entities/tarefa.dart';

/// Conta de demonstração usada no pitch (Product Demo Day).
const emailDemo = 'professora@ritmo.app';
const senhaDemo = 'ritmo123';
const nomeDemo = 'Ana Souza';

/// Rotina fictícia de uma professora com duas turmas. As datas são relativas
/// a [agora] para que a demonstração faça sentido em qualquer dia.
List<Tarefa> tarefasDeExemplo(DateTime agora) {
  DateTime dia(int deslocamento, [int hora = 18]) =>
      DateTime(agora.year, agora.month, agora.day + deslocamento, hora);

  return [
    // Pendentes
    Tarefa(
      id: 'ex-1',
      titulo: 'Lançar notas da AV1 no AVA',
      turma: 'Turma B',
      importancia: Importancia.alta,
      prazo: dia(0),
      minutosEstimados: 40,
      criadaEm: dia(-6),
    ),
    Tarefa(
      id: 'ex-2',
      titulo: 'Corrigir provas',
      descricao: '32 provas, questões discursivas.',
      turma: 'Turma A',
      importancia: Importancia.alta,
      prazo: dia(1),
      minutosEstimados: 150,
      criadaEm: dia(-5),
    ),
    Tarefa(
      id: 'ex-3',
      titulo: 'Enviar comunicado sobre a feira de ciências',
      turma: 'Turma B',
      importancia: Importancia.media,
      prazo: dia(2),
      minutosEstimados: 20,
      criadaEm: dia(-3),
    ),
    Tarefa(
      id: 'ex-4',
      titulo: 'Planejar aula 12 — Funções',
      turma: 'Turma A',
      importancia: Importancia.alta,
      prazo: dia(6),
      minutosEstimados: 90,
      criadaEm: dia(-2),
    ),
    Tarefa(
      id: 'ex-5',
      titulo: 'Formação continuada — módulo 3',
      importancia: Importancia.media,
      prazo: dia(18),
      minutosEstimados: 120,
      criadaEm: dia(-10),
    ),
    Tarefa(
      id: 'ex-6',
      titulo: 'Responder planilha de horários da coordenação',
      importancia: Importancia.baixa,
      prazo: dia(1),
      minutosEstimados: 15,
      criadaEm: dia(-1),
    ),
    Tarefa(
      id: 'ex-7',
      titulo: 'Organizar pasta de materiais no Drive',
      importancia: Importancia.baixa,
      minutosEstimados: 30,
      criadaEm: dia(-12),
    ),

    // Concluídas nas últimas semanas (alimentam os gráficos)
    ..._concluidas(dia),
  ];
}

List<Tarefa> _concluidas(DateTime Function(int, [int]) dia) {
  // (dias atrás, título, turma, estimado, realizado)
  const historico = [
    (1, 'Preparar slides da aula 11', 'Turma A', 60, 75),
    (2, 'Corrigir lista de exercícios 4', 'Turma B', 45, 50),
    (8, 'Montar a AV1', 'Turma A', 120, 150),
    (9, 'Corrigir lista de exercícios 3', 'Turma B', 45, 40),
    (10, 'Atualizar plano de ensino', null, 60, 60),
    (15, 'Planejar aula 9', 'Turma A', 90, 110),
    (16, 'Corrigir relatórios de laboratório', 'Turma B', 120, 135),
    (17, 'Responder dúvidas no fórum', null, 30, 25),
    (18, 'Planejar aula 10', 'Turma A', 90, 80),
    (23, 'Elaborar lista de exercícios 3', 'Turma B', 60, 70),
    (24, 'Reunião de alinhamento — ata', null, 30, 45),
  ];
  return [
    for (final (diasAtras, titulo, turma, estimado, realizado) in historico)
      Tarefa(
        id: 'ex-c$diasAtras',
        titulo: titulo,
        turma: turma,
        importancia: Importancia.media,
        prazo: dia(-diasAtras + 1),
        criadaEm: dia(-diasAtras - 5),
        concluida: true,
        concluidaEm: dia(-diasAtras, 16),
        minutosEstimados: estimado,
        minutosRealizados: realizado,
      ),
  ];
}

List<EventoDeCalendario> eventosDeExemplo(DateTime agora) {
  EventoDeCalendario evento(
    String id,
    String titulo,
    int deslocamento,
    int hora,
    int minuto,
    int duracaoMin, {
    String? turma,
    String? local,
  }) {
    final inicio =
        DateTime(agora.year, agora.month, agora.day + deslocamento, hora, minuto);
    return EventoDeCalendario(
      id: id,
      titulo: titulo,
      inicio: inicio,
      fim: inicio.add(Duration(minutes: duracaoMin)),
      turma: turma,
      local: local,
    );
  }

  return [
    evento('ev-1', 'Aula — Turma B', 0, 8, 0, 100, turma: 'Turma B', local: 'Sala 204'),
    evento('ev-2', 'Atendimento a alunos', 0, 10, 0, 60, local: 'Sala dos professores'),
    evento('ev-3', 'Aula — Turma A', 0, 19, 0, 100, turma: 'Turma A', local: 'Lab. 3'),
    evento('ev-4', 'Reunião pedagógica', 1, 14, 0, 90, local: 'Auditório'),
    evento('ev-5', 'Aula — Turma A', 2, 19, 0, 100, turma: 'Turma A', local: 'Lab. 3'),
    evento('ev-6', 'Aula — Turma B', 3, 8, 0, 100, turma: 'Turma B', local: 'Sala 204'),
    evento('ev-7', 'Conselho de classe', 5, 16, 0, 120, local: 'Auditório'),
  ];
}
