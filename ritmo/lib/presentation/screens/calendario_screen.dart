import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../core/formatacao.dart';
import '../../domain/entities/evento_de_calendario.dart';
import '../../domain/entities/tarefa.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';
import '../widgets/tarefa_card.dart';
import 'evento_form_screen.dart';

/// Calendário mensal que mostra compromissos e prazos de tarefas juntos.
/// Segurar um item da lista do dia e soltá-lo sobre outro dia do mês
/// reagenda o item (Bloco 2, seção 3.3).
class CalendarioScreen extends ConsumerStatefulWidget {
  const CalendarioScreen({super.key});

  @override
  ConsumerState<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends ConsumerState<CalendarioScreen> {
  late DateTime _mes;
  late DateTime _diaSelecionado;

  @override
  void initState() {
    super.initState();
    final hoje = DateUtils.dateOnly(ref.read(relogioProvider)());
    _mes = DateTime(hoje.year, hoje.month);
    _diaSelecionado = hoje;
  }

  void _mudarMes(int delta) =>
      setState(() => _mes = DateTime(_mes.year, _mes.month + delta));

  Future<void> _reagendar(Object item, DateTime dia) async {
    if (item is EventoDeCalendario) {
      if (DateUtils.isSameDay(item.inicio, dia)) return;
      await ref.read(eventoRepositoryProvider).salvar(item.moverParaDia(dia));
      if (mounted) avisar(context, '"${item.titulo}" movido para ${diaMes(dia)}.');
    } else if (item is Tarefa) {
      if (item.prazo != null && DateUtils.isSameDay(item.prazo, dia)) return;
      await ref.read(tarefaRepositoryProvider).salvar(
          item.reagendar(DateTime(dia.year, dia.month, dia.day, 23, 59)));
      if (mounted) avisar(context, 'Prazo de "${item.titulo}" agora é ${diaMes(dia)}.');
    }
    setState(() => _diaSelecionado = dia);
  }

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(relogioProvider)();
    final eventos = ref.watch(eventosProvider).valueOrNull ?? const [];
    final tarefas = ref.watch(tarefasOrdenadasProvider).valueOrNull ?? const [];

    final eventosDoDia = eventos
        .where((e) => DateUtils.isSameDay(e.inicio, _diaSelecionado))
        .toList();
    final tarefasDoDia = tarefas
        .where((t) =>
            t.prazo != null && DateUtils.isSameDay(t.prazo, _diaSelecionado))
        .toList();

    return ConteudoCentralizado(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Mês anterior',
                onPressed: () => _mudarMes(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  mesAno(_mes),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700, color: azulMarinho),
                ),
              ),
              IconButton(
                tooltip: 'Próximo mês',
                onPressed: () => _mudarMes(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          _GradeDoMes(
            mes: _mes,
            hoje: hoje,
            selecionado: _diaSelecionado,
            eventos: eventos,
            tarefas: tarefas,
            aoSelecionar: (d) => setState(() => _diaSelecionado = d),
            aoSoltar: _reagendar,
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              _Legenda(cor: azulMarinho, texto: 'compromisso'),
              SizedBox(width: 16),
              _Legenda(cor: dourado, texto: 'prazo de tarefa'),
            ],
          ),
          TituloDeSecao(
            dataPorExtenso(_diaSelecionado),
            trailing: IconButton(
              tooltip: 'Novo compromisso neste dia',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () =>
                  abrirFormularioDeEvento(context, dia: _diaSelecionado),
            ),
          ),
          if (eventosDoDia.isEmpty && tarefasDoDia.isEmpty)
            const EstadoVazio(
              icone: Icons.event_busy_outlined,
              mensagem: 'Nada marcado para este dia.',
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 6, left: 4),
              child: Text(
                'Dica: segure um item e solte sobre outro dia para reagendar.',
                style: TextStyle(fontSize: 12, color: cinzaTexto),
              ),
            ),
          for (final e in eventosDoDia)
            _Arrastavel(item: e, rotulo: e.titulo, child: _EventoTile(evento: e)),
          for (final t in tarefasDoDia)
            _Arrastavel(item: t, rotulo: t.titulo, child: TarefaCard(tarefa: t)),
        ],
      ),
    );
  }
}

class _GradeDoMes extends StatelessWidget {
  const _GradeDoMes({
    required this.mes,
    required this.hoje,
    required this.selecionado,
    required this.eventos,
    required this.tarefas,
    required this.aoSelecionar,
    required this.aoSoltar,
  });

  final DateTime mes;
  final DateTime hoje;
  final DateTime selecionado;
  final List<EventoDeCalendario> eventos;
  final List<Tarefa> tarefas;
  final ValueChanged<DateTime> aoSelecionar;
  final Future<void> Function(Object item, DateTime dia) aoSoltar;

  @override
  Widget build(BuildContext context) {
    // Começa na segunda-feira da semana que contém o dia 1.
    final primeiro = DateTime(mes.year, mes.month, 1);
    final inicio = DateTime(mes.year, mes.month, 1 - (primeiro.weekday - 1));
    final diasNoMes = DateUtils.getDaysInMonth(mes.year, mes.month);
    final semanas = ((primeiro.weekday - 1 + diasNoMes) / 7).ceil();

    return Column(
      children: [
        Row(
          children: [
            for (final d in diasDaSemanaCurtos)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(d,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: cinzaTexto, fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        ),
        for (var s = 0; s < semanas; s++)
          Row(
            children: [
              for (var d = 0; d < 7; d++)
                Expanded(
                  child: _CelulaDoDia(
                    dia: DateTime(inicio.year, inicio.month, inicio.day + s * 7 + d),
                    mes: mes,
                    hoje: hoje,
                    selecionado: selecionado,
                    eventos: eventos,
                    tarefas: tarefas,
                    aoSelecionar: aoSelecionar,
                    aoSoltar: aoSoltar,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _CelulaDoDia extends StatelessWidget {
  const _CelulaDoDia({
    required this.dia,
    required this.mes,
    required this.hoje,
    required this.selecionado,
    required this.eventos,
    required this.tarefas,
    required this.aoSelecionar,
    required this.aoSoltar,
  });

  final DateTime dia;
  final DateTime mes;
  final DateTime hoje;
  final DateTime selecionado;
  final List<EventoDeCalendario> eventos;
  final List<Tarefa> tarefas;
  final ValueChanged<DateTime> aoSelecionar;
  final Future<void> Function(Object item, DateTime dia) aoSoltar;

  @override
  Widget build(BuildContext context) {
    final doMes = dia.month == mes.month;
    final ehSelecionado = DateUtils.isSameDay(dia, selecionado);
    final ehHoje = DateUtils.isSameDay(dia, hoje);
    final temEvento = eventos.any((e) => DateUtils.isSameDay(e.inicio, dia));
    final temTarefa = tarefas.any((t) =>
        !t.concluida && t.prazo != null && DateUtils.isSameDay(t.prazo, dia));

    return DragTarget<Object>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (detalhes) => aoSoltar(detalhes.data, dia),
      builder: (context, candidatos, _) {
        final recebendo = candidatos.isNotEmpty;
        return GestureDetector(
          onTap: () => aoSelecionar(dia),
          child: AspectRatio(
            aspectRatio: 1.1,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: recebendo
                    ? douradoClaro
                    : ehSelecionado
                        ? azulMarinho
                        : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: recebendo || ehHoje ? dourado : Colors.black12,
                  width: recebendo || ehHoje ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${dia.day}',
                    style: TextStyle(
                      fontWeight: ehHoje ? FontWeight.w800 : FontWeight.w500,
                      color: ehSelecionado && !recebendo
                          ? Colors.white
                          : doMes
                              ? azulMarinho
                              : Colors.black26,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (temEvento)
                        _Ponto(cor: ehSelecionado ? Colors.white : azulMarinho),
                      if (temTarefa) const _Ponto(cor: dourado),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Ponto extends StatelessWidget {
  const _Ponto({required this.cor});
  final Color cor;

  @override
  Widget build(BuildContext context) => Container(
        width: 6,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
      );
}

class _Legenda extends StatelessWidget {
  const _Legenda({required this.cor, required this.texto});
  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(children: [
        _Ponto(cor: cor),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(fontSize: 12, color: cinzaTexto)),
      ]);
}

class _Arrastavel extends StatelessWidget {
  const _Arrastavel({
    required this.item,
    required this.rotulo,
    required this.child,
  });

  final Object item;
  final String rotulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<Object>(
      data: item,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        color: azulMarinho,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(rotulo, style: const TextStyle(color: Colors.white)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: child),
      child: child,
    );
  }
}

class _EventoTile extends StatelessWidget {
  const _EventoTile({required this.evento});
  final EventoDeCalendario evento;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Colors.black12),
      ),
      child: ListTile(
        leading: Text(
          '${hora(evento.inicio)}\n${hora(evento.fim)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontWeight: FontWeight.w700, color: azulMarinho, height: 1.4),
        ),
        title: Text(evento.titulo,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text([
          duracao(evento.duracao.inMinutes),
          if (evento.local != null) evento.local!,
        ].join(' · ')),
        trailing: const Icon(Icons.drag_indicator, color: Colors.black26),
        onTap: () => abrirFormularioDeEvento(context, evento: evento),
      ),
    );
  }
}
