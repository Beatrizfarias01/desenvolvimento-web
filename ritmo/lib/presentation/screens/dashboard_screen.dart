import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../core/formatacao.dart';
import '../../domain/entities/evento_de_calendario.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';
import '../widgets/tarefa_card.dart';
import 'home_shell.dart';

/// Visão do dia. Segue o limite definido no Bloco 2 (seção 3.5): apenas três
/// blocos de informação — tarefas prioritárias, próximo compromisso e
/// progresso semanal.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const tarefasVisiveis = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agora = ref.watch(relogioProvider)();
    final usuario = ref.watch(usuarioProvider).valueOrNull;
    final tarefas = ref.watch(tarefasOrdenadasProvider);
    final eventos = ref.watch(eventosProvider);
    final metricas = ref.watch(metricasProvider);

    return ConteudoCentralizado(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          const SizedBox(height: 8),
          Text(
            'Olá, ${usuario?.primeiroNome ?? 'professor(a)'}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700, color: azulMarinho),
          ),
          Text(dataPorExtenso(agora),
              style: const TextStyle(color: cinzaTexto)),

          // 1. Tarefas prioritárias
          TituloDeSecao(
            'Para fazer primeiro',
            trailing: TextButton(
              onPressed: () => ref.read(abaAtualProvider.notifier).state = 2,
              child: const Text('Ver todas'),
            ),
          ),
          tarefas.when(
            data: (lista) {
              final pendentes =
                  lista.where((t) => !t.concluida).take(tarefasVisiveis);
              if (pendentes.isEmpty) {
                return const EstadoVazio(
                  icone: Icons.celebration_outlined,
                  mensagem: 'Nenhuma tarefa pendente. Bom descanso!',
                );
              }
              return Column(children: [
                for (final t in pendentes) TarefaCard(tarefa: t, compacto: true),
              ]);
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Erro ao carregar tarefas: $e'),
          ),

          // 2. Próximo compromisso
          const TituloDeSecao('Próximo compromisso'),
          eventos.when(
            data: (lista) => _ProximoCompromisso(eventos: lista, agora: agora),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Erro ao carregar agenda: $e'),
          ),

          // 3. Progresso semanal
          const TituloDeSecao('Progresso da semana'),
          metricas.when(
            data: (m) => Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        key: const Key('progresso-semanal'),
                        value: m.progresso,
                        minHeight: 14,
                        color: dourado,
                        backgroundColor: fundo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      m.totalDaSemana == 0
                          ? 'Nenhuma tarefa com prazo nesta semana.'
                          : '${(m.progresso * 100).round()}% concluído · '
                              '${m.concluidasNaSemana} de ${m.totalDaSemana} '
                              'tarefas da semana',
                      style: const TextStyle(color: cinzaTexto),
                    ),
                  ],
                ),
              ),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Erro: $e'),
          ),
        ],
      ),
    );
  }
}

class _ProximoCompromisso extends ConsumerWidget {
  const _ProximoCompromisso({required this.eventos, required this.agora});

  final List<EventoDeCalendario> eventos;
  final DateTime agora;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Considera o que ainda não terminou (inclui o que está acontecendo).
    final futuros = eventos.where((e) => e.fim.isAfter(agora)).toList();
    if (futuros.isEmpty) {
      return const EstadoVazio(
        icone: Icons.event_available_outlined,
        mensagem: 'Nenhum compromisso agendado.',
      );
    }
    final proximo = futuros.first;
    final emAndamento = !proximo.inicio.isAfter(agora);
    final restantesHoje = futuros
        .skip(1)
        .where((e) => DateUtils.isSameDay(e.inicio, agora))
        .length;

    return Card(
      elevation: 0,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: azulMarinho,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            hora(proximo.inicio),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(proximo.titulo,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text([
          if (emAndamento)
            'Acontecendo agora'
          else if (!DateUtils.isSameDay(proximo.inicio, agora))
            dataPorExtenso(proximo.inicio),
          if (proximo.local != null) proximo.local!,
          if (restantesHoje > 0)
            '+$restantesHoje ${restantesHoje == 1 ? 'outro' : 'outros'} hoje',
        ].join(' · ')),
        onTap: () => ref.read(abaAtualProvider.notifier).state = 1,
      ),
    );
  }
}
