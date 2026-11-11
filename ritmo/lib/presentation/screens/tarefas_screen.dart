import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../domain/entities/quadrante.dart';
import '../../domain/entities/tarefa.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';
import '../widgets/tarefa_card.dart';

/// Gerenciador de tarefas organizado pela matriz urgente/importante.
class TarefasScreen extends ConsumerWidget {
  const TarefasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tarefas = ref.watch(tarefasFiltradasProvider);
    final priorizador = ref.watch(priorizadorProvider);
    final agora = ref.watch(relogioProvider)();

    return ConteudoCentralizado(
      child: Column(
        children: [
          const _FiltroDeTurma(),
          Expanded(
            child: tarefas.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Erro: $e')),
              data: (lista) {
                final pendentes = lista.where((t) => !t.concluida).toList();
                final concluidas = lista.where((t) => t.concluida).toList();

                // Agrupa mantendo a ordem calculada pelo domínio.
                final grupos = <Quadrante, List<Tarefa>>{};
                for (final t in pendentes) {
                  grupos
                      .putIfAbsent(priorizador.quadrante(t, agora), () => [])
                      .add(t);
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  children: [
                    if (pendentes.isEmpty)
                      const EstadoVazio(
                        icone: Icons.task_alt,
                        mensagem: 'Nenhuma tarefa pendente por aqui.',
                      ),
                    for (final q in Quadrante.values)
                      if (grupos[q] != null) ...[
                        TituloDeSecao(
                          '${q.titulo} · ${q.acao}',
                          cor: q == Quadrante.fazerAgora
                              ? const Color(0xFF9A7A12)
                              : azulMarinho,
                          trailing: Text('${grupos[q]!.length}',
                              style: const TextStyle(color: cinzaTexto)),
                        ),
                        for (final t in grupos[q]!) _ItemRemovivel(tarefa: t),
                      ],
                    if (concluidas.isNotEmpty)
                      Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                          title: Text('Concluídas (${concluidas.length})',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: cinzaTexto)),
                          children: [
                            for (final t in concluidas) _ItemRemovivel(tarefa: t),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltroDeTurma extends ConsumerWidget {
  const _FiltroDeTurma();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final turmas = ref.watch(turmasProvider);
    final selecionada = ref.watch(filtroTurmaProvider);
    if (turmas.isEmpty) return const SizedBox(height: 8);

    void selecionar(String? turma) =>
        ref.read(filtroTurmaProvider.notifier).state = turma;

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          ChoiceChip(
            label: const Text('Todas'),
            selected: selecionada == null,
            onSelected: (_) => selecionar(null),
          ),
          for (final t in turmas) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(t),
              selected: selecionada == t,
              onSelected: (_) => selecionar(selecionada == t ? null : t),
            ),
          ],
        ],
      ),
    );
  }
}

/// Deslizar para a esquerda exclui, sempre com confirmação.
class _ItemRemovivel extends ConsumerWidget {
  const _ItemRemovivel({required this.tarefa});

  final Tarefa tarefa;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey('tarefa-${tarefa.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => confirmar(
        context,
        titulo: 'Excluir tarefa?',
        mensagem: '"${tarefa.titulo}" será removida.',
      ),
      onDismissed: (_) {
        ref.read(tarefaRepositoryProvider).excluir(tarefa.id);
        avisar(context, 'Tarefa excluída.');
      },
      child: TarefaCard(tarefa: tarefa),
    );
  }
}
