import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../state/providers.dart';
import 'acompanhamento_screen.dart';
import 'calendario_screen.dart';
import 'configuracoes_screen.dart';
import 'dashboard_screen.dart';
import 'evento_form_screen.dart';
import 'tarefa_form_screen.dart';
import 'tarefas_screen.dart';

/// Aba selecionada. Fica num provider para que o Dashboard consiga levar o
/// usuário direto para Tarefas ou Agenda.
final abaAtualProvider = StateProvider<int>((ref) => 0);

class _Aba {
  const _Aba(this.rotulo, this.titulo, this.icone, this.iconeAtivo);
  final String rotulo;
  final String titulo;
  final IconData icone;
  final IconData iconeAtivo;
}

const _abas = [
  _Aba('Início', 'Hoje', Icons.home_outlined, Icons.home),
  _Aba('Agenda', 'Calendário', Icons.calendar_month_outlined,
      Icons.calendar_month),
  _Aba('Tarefas', 'Tarefas', Icons.checklist_outlined, Icons.checklist),
  _Aba('Gráficos', 'Acompanhamento', Icons.insights_outlined, Icons.insights),
];

/// Estrutura da área logada. Em telas estreitas (celular) usa barra
/// inferior; em telas largas (navegador no computador) usa menu lateral.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const larguraParaMenuLateral = 840.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aba = ref.watch(abaAtualProvider);
    void irPara(int i) => ref.read(abaAtualProvider.notifier).state = i;

    final conteudo = IndexedStack(
      index: aba,
      children: const [
        DashboardScreen(),
        CalendarioScreen(),
        TarefasScreen(),
        AcompanhamentoScreen(),
      ],
    );

    return LayoutBuilder(builder: (context, constraints) {
      final largo = constraints.maxWidth >= larguraParaMenuLateral;

      return Scaffold(
        appBar: AppBar(
          title: Text(_abas[aba].titulo),
          actions: [
            const _IndicadorDeSincronizacao(),
            IconButton(
              tooltip: 'Configurações',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const ConfiguracoesScreen())),
            ),
          ],
        ),
        body: largo
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: aba,
                    onDestinationSelected: irPara,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final a in _abas)
                        NavigationRailDestination(
                          icon: Icon(a.icone),
                          selectedIcon: Icon(a.iconeAtivo),
                          label: Text(a.rotulo),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: conteudo),
                ],
              )
            : conteudo,
        bottomNavigationBar: largo
            ? null
            : NavigationBar(
                selectedIndex: aba,
                onDestinationSelected: irPara,
                destinations: [
                  for (final a in _abas)
                    NavigationDestination(
                      icon: Icon(a.icone),
                      selectedIcon: Icon(a.iconeAtivo),
                      label: a.rotulo,
                    ),
                ],
              ),
        floatingActionButton: switch (aba) {
          1 => FloatingActionButton.extended(
              heroTag: 'novo-evento',
              onPressed: () => abrirFormularioDeEvento(context),
              icon: const Icon(Icons.add),
              label: const Text('Compromisso'),
            ),
          0 || 2 => FloatingActionButton.extended(
              key: const Key('botao-nova-tarefa'),
              heroTag: 'nova-tarefa',
              onPressed: () => abrirFormularioDeTarefa(context),
              icon: const Icon(Icons.add),
              label: const Text('Tarefa'),
            ),
          _ => null,
        },
      );
    });
  }
}

/// Mostra de onde vêm os dados (heurística de Nielsen: visibilidade do
/// estado do sistema).
class _IndicadorDeSincronizacao extends ConsumerWidget {
  const _IndicadorDeSincronizacao();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origem = ref.watch(origemDosDadosProvider);
    final carregando = ref.watch(tarefasProvider).isLoading;
    return Tooltip(
      message: origem,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: carregando
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.cloud_done_outlined, color: dourado),
      ),
    );
  }
}
