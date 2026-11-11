import 'importancia.dart';

/// Uma obrigação do professor: corrigir provas, lançar notas, planejar aula...
///
/// A entidade é imutável. Concluir ou reabrir uma tarefa gera uma nova
/// instância, o que simplifica a sincronização com o banco e os testes.
class Tarefa {
  const Tarefa({
    required this.id,
    required this.titulo,
    required this.importancia,
    required this.criadaEm,
    this.descricao = '',
    this.prazo,
    this.turma,
    this.concluida = false,
    this.concluidaEm,
    this.minutosEstimados,
    this.minutosRealizados,
  });

  final String id;
  final String titulo;
  final String descricao;
  final Importancia importancia;
  final DateTime criadaEm;

  /// Data-limite. Tarefas sem prazo nunca são consideradas urgentes.
  final DateTime? prazo;

  /// Turma ou disciplina, usada no filtro da tela de tarefas.
  final String? turma;

  final bool concluida;
  final DateTime? concluidaEm;

  /// Tempo que o professor imaginou gastar (alimenta o gráfico
  /// "estimado x realizado").
  final int? minutosEstimados;

  /// Tempo informado ao concluir a tarefa.
  final int? minutosRealizados;

  Tarefa concluir(DateTime quando, {int? minutosRealizados}) => Tarefa(
        id: id,
        titulo: titulo,
        descricao: descricao,
        importancia: importancia,
        criadaEm: criadaEm,
        prazo: prazo,
        turma: turma,
        concluida: true,
        concluidaEm: quando,
        minutosEstimados: minutosEstimados,
        minutosRealizados: minutosRealizados ?? this.minutosRealizados,
      );

  Tarefa reabrir() => Tarefa(
        id: id,
        titulo: titulo,
        descricao: descricao,
        importancia: importancia,
        criadaEm: criadaEm,
        prazo: prazo,
        turma: turma,
        minutosEstimados: minutosEstimados,
      );

  /// Usado pelo arrastar-e-soltar do calendário.
  Tarefa reagendar(DateTime novoPrazo) => Tarefa(
        id: id,
        titulo: titulo,
        descricao: descricao,
        importancia: importancia,
        criadaEm: criadaEm,
        prazo: novoPrazo,
        turma: turma,
        concluida: concluida,
        concluidaEm: concluidaEm,
        minutosEstimados: minutosEstimados,
        minutosRealizados: minutosRealizados,
      );
}
