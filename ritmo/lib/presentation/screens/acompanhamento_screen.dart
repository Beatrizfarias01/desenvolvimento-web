import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../core/formatacao.dart';
import '../../domain/usecases/calcular_metricas.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';

/// Gráficos de rotina: tarefas concluídas por semana e tempo estimado
/// versus realizado.
class AcompanhamentoScreen extends ConsumerWidget {
  const AcompanhamentoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricas = ref.watch(metricasProvider);

    return ConteudoCentralizado(
      child: metricas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (m) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Resumo(metricas: m),
            const TituloDeSecao('Tarefas concluídas por semana'),
            _CartaoGrafico(child: _GraficoConcluidas(historico: m.historico)),
            const TituloDeSecao('Tempo estimado × realizado (horas)'),
            _CartaoGrafico(
              rodape: const Row(children: [
                _ItemLegenda(cor: azulMarinho, texto: 'Estimado'),
                SizedBox(width: 16),
                _ItemLegenda(cor: dourado, texto: 'Realizado'),
              ]),
              child: _GraficoTempo(historico: m.historico),
            ),
            const SizedBox(height: 12),
            _Leitura(historico: m.historico),
          ],
        ),
      ),
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo({required this.metricas});
  final MetricasDeRotina metricas;

  @override
  Widget build(BuildContext context) {
    final h = metricas.historico;
    final media = h.isEmpty
        ? 0.0
        : h.fold<int>(0, (s, x) => s + x.concluidas) / h.length;

    Widget numero(String valor, String rotulo) => Expanded(
          child: Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Column(children: [
                Text(valor,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: azulMarinho)),
                const SizedBox(height: 2),
                Text(rotulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: cinzaTexto)),
              ]),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(children: [
        numero('${metricas.concluidasNaSemana}', 'concluídas\nnesta semana'),
        numero('${(metricas.progresso * 100).round()}%', 'da semana\nconcluído'),
        numero(media.toStringAsFixed(1), 'média por\nsemana'),
      ]),
    );
  }
}

class _CartaoGrafico extends StatelessWidget {
  const _CartaoGrafico({required this.child, this.rodape});
  final Widget child;
  final Widget? rodape;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 20, 12),
          child: Column(children: [
            SizedBox(height: 200, child: child),
            if (rodape != null) ...[
              const SizedBox(height: 8),
              Padding(padding: const EdgeInsets.only(left: 12), child: rodape),
            ],
          ]),
        ),
      );
}

FlTitlesData _titulos({
  required List<SemanaDeRotina> historico,
  required double intervaloY,
}) {
  const nenhum = AxisTitles(sideTitles: SideTitles(showTitles: false));
  return FlTitlesData(
    topTitles: nenhum,
    rightTitles: nenhum,
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: intervaloY,
        getTitlesWidget: (valor, meta) => Text(
          valor == valor.roundToDouble()
              ? valor.toInt().toString()
              : valor.toStringAsFixed(1),
          style: const TextStyle(fontSize: 11, color: cinzaTexto),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 26,
        interval: 1,
        getTitlesWidget: (valor, meta) {
          final i = valor.toInt();
          if (i < 0 || i >= historico.length || valor != i.toDouble()) {
            return const SizedBox.shrink();
          }
          final atual = i == historico.length - 1;
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              atual ? 'Esta' : diaMes(historico[i].inicio),
              style: TextStyle(
                fontSize: 11,
                color: atual ? azulMarinho : cinzaTexto,
                fontWeight: atual ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _GraficoConcluidas extends StatelessWidget {
  const _GraficoConcluidas({required this.historico});
  final List<SemanaDeRotina> historico;

  @override
  Widget build(BuildContext context) {
    final maximo = historico.fold<int>(0, (m, s) => s.concluidas > m ? s.concluidas : m);
    return BarChart(
      BarChartData(
        maxY: (maximo + 1).toDouble(),
        gridData: const FlGridData(drawVerticalLine: false, horizontalInterval: 1),
        borderData: FlBorderData(show: false),
        titlesData: _titulos(historico: historico, intervaloY: 1),
        barGroups: [
          for (var i = 0; i < historico.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: historico[i].concluidas.toDouble(),
                width: 26,
                // Semana atual em dourado, as anteriores em azul-marinho.
                color: i == historico.length - 1 ? dourado : azulMarinho,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ]),
        ],
      ),
    );
  }
}

class _GraficoTempo extends StatelessWidget {
  const _GraficoTempo({required this.historico});
  final List<SemanaDeRotina> historico;

  @override
  Widget build(BuildContext context) {
    List<FlSpot> pontos(int Function(SemanaDeRotina) minutos) => [
          for (var i = 0; i < historico.length; i++)
            FlSpot(i.toDouble(), minutos(historico[i]) / 60),
        ];

    LineChartBarData linha(List<FlSpot> spots, Color cor) => LineChartBarData(
          spots: spots,
          color: cor,
          barWidth: 3,
          dotData: const FlDotData(show: true),
        );

    return LineChart(
      LineChartData(
        minY: 0,
        minX: 0,
        maxX: (historico.length - 1).toDouble(),
        gridData: const FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: _titulos(historico: historico, intervaloY: 1),
        lineBarsData: [
          linha(pontos((s) => s.minutosEstimados), azulMarinho),
          linha(pontos((s) => s.minutosRealizados), dourado),
        ],
      ),
    );
  }
}

class _ItemLegenda extends StatelessWidget {
  const _ItemLegenda({required this.cor, required this.texto});
  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 14, height: 3, color: cor),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 12, color: cinzaTexto)),
      ]);
}

/// Uma frase que traduz o gráfico em informação útil.
class _Leitura extends StatelessWidget {
  const _Leitura({required this.historico});
  final List<SemanaDeRotina> historico;

  @override
  Widget build(BuildContext context) {
    final estimado = historico.fold<int>(0, (s, x) => s + x.minutosEstimados);
    final realizado = historico.fold<int>(0, (s, x) => s + x.minutosRealizados);
    if (estimado == 0) {
      return const Text(
        'Informe o tempo estimado e o tempo gasto ao concluir tarefas para '
        'comparar planejamento e execução.',
        style: TextStyle(color: cinzaTexto),
      );
    }
    final diferenca = ((realizado - estimado) / estimado * 100).round();
    final texto = diferenca.abs() <= 5
        ? 'Suas estimativas estão certeiras: o tempo gasto ficou próximo do planejado.'
        : diferenca > 0
            ? 'Nas últimas semanas as tarefas levaram $diferenca% a mais do que o '
                'estimado. Vale reservar uma folga maior no planejamento.'
            : 'Nas últimas semanas as tarefas levaram ${-diferenca}% a menos do que o '
                'estimado.';
    return Card(
      elevation: 0,
      color: douradoClaro,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          const Icon(Icons.lightbulb_outline, color: azulMarinho),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ]),
      ),
    );
  }
}
