import '../entities/tarefa.dart';

/// Números de uma semana, usados nos gráficos de acompanhamento.
class SemanaDeRotina {
  const SemanaDeRotina({
    required this.inicio,
    required this.concluidas,
    required this.minutosEstimados,
    required this.minutosRealizados,
  });

  /// Segunda-feira da semana, à meia-noite.
  final DateTime inicio;
  final int concluidas;

  /// Soma dos tempos das tarefas concluídas na semana que tinham
  /// estimativa e tempo realizado informados.
  final int minutosEstimados;
  final int minutosRealizados;
}

class MetricasDeRotina {
  const MetricasDeRotina({
    required this.concluidasNaSemana,
    required this.totalDaSemana,
    required this.historico,
  });

  final int concluidasNaSemana;
  final int totalDaSemana;

  /// Semanas em ordem cronológica; a última é a semana atual.
  final List<SemanaDeRotina> historico;

  /// Fração entre 0 e 1 exibida na barra de progresso do Dashboard.
  double get progresso =>
      totalDaSemana == 0 ? 0 : concluidasNaSemana / totalDaSemana;
}

/// Segunda-feira da semana de [data], à meia-noite.
DateTime inicioDaSemana(DateTime data) =>
    DateTime(data.year, data.month, data.day - (data.weekday - 1));

class CalcularMetricas {
  const CalcularMetricas({this.semanasNoHistorico = 5});

  final int semanasNoHistorico;

  MetricasDeRotina call(Iterable<Tarefa> tarefas, DateTime agora) {
    final inicioAtual = inicioDaSemana(agora);
    final fimAtual = _somarDias(inicioAtual, 7);

    // Tarefas "da semana": vencem nesta semana ou foram concluídas nela.
    final daSemana = tarefas.where((t) =>
        _dentro(t.prazo, inicioAtual, fimAtual) ||
        (t.concluida && _dentro(t.concluidaEm, inicioAtual, fimAtual)));

    final historico = <SemanaDeRotina>[];
    for (var i = semanasNoHistorico - 1; i >= 0; i--) {
      final inicio = _somarDias(inicioAtual, -7 * i);
      final fim = _somarDias(inicio, 7);
      final concluidas = tarefas
          .where((t) => t.concluida && _dentro(t.concluidaEm, inicio, fim))
          .toList();
      final comTempos = concluidas.where(
          (t) => t.minutosEstimados != null && t.minutosRealizados != null);
      historico.add(SemanaDeRotina(
        inicio: inicio,
        concluidas: concluidas.length,
        minutosEstimados:
            comTempos.fold(0, (soma, t) => soma + t.minutosEstimados!),
        minutosRealizados:
            comTempos.fold(0, (soma, t) => soma + t.minutosRealizados!),
      ));
    }

    return MetricasDeRotina(
      concluidasNaSemana: daSemana.where((t) => t.concluida).length,
      totalDaSemana: daSemana.length,
      historico: historico,
    );
  }

  static DateTime _somarDias(DateTime d, int dias) =>
      DateTime(d.year, d.month, d.day + dias);

  static bool _dentro(DateTime? data, DateTime inicio, DateTime fim) =>
      data != null && !data.isBefore(inicio) && data.isBefore(fim);
}
