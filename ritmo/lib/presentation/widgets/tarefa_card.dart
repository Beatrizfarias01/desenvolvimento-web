import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../core/formatacao.dart';
import '../../domain/entities/quadrante.dart';
import '../../domain/entities/tarefa.dart';
import '../../state/providers.dart';
import '../screens/tarefa_form_screen.dart';

/// Cartão de tarefa usado no Dashboard, na lista de tarefas e no calendário.
class TarefaCard extends ConsumerWidget {
  const TarefaCard({super.key, required this.tarefa, this.compacto = false});

  final Tarefa tarefa;

  /// No Dashboard o cartão esconde a pontuação para reduzir ruído visual.
  final bool compacto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priorizador = ref.watch(priorizadorProvider);
    final agora = ref.watch(relogioProvider)();
    final quadrante = priorizador.quadrante(tarefa, agora);
    final destaque = !tarefa.concluida && quadrante == Quadrante.fazerAgora;
    final atrasada = !tarefa.concluida &&
        (priorizador.diasAtePrazo(tarefa, agora) ?? 0) < 0;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: destaque ? dourado : Colors.black12,
          width: destaque ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => abrirFormularioDeTarefa(context, tarefa: tarefa),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Faixa lateral dourada: prioridade alta sem precisar ler texto
              // (affordance, Norman 2013).
              Container(width: 5, color: destaque ? dourado : Colors.transparent),
              Checkbox(
                value: tarefa.concluida,
                activeColor: azulMarinho,
                onChanged: (_) => alternarConclusao(context, ref, tarefa),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tarefa.titulo,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: tarefa.concluida
                              ? TextDecoration.lineThrough
                              : null,
                          color: tarefa.concluida ? cinzaTexto : azulMarinho,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (tarefa.turma != null) tarefa.turma!,
                          if (tarefa.concluida && tarefa.concluidaEm != null)
                            'Concluída em ${diaMes(tarefa.concluidaEm!)}'
                          else
                            priorizador.motivo(tarefa, agora),
                        ].join(' · '),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: atrasada ? Colors.red.shade700 : cinzaTexto,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!compacto && !tarefa.concluida)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: Tooltip(
                      message: 'Pontuação de prioridade (0 a 100)',
                      child: _Pontuacao(
                        valor: priorizador.pontuacao(tarefa, agora),
                        destaque: destaque,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pontuacao extends StatelessWidget {
  const _Pontuacao({required this.valor, required this.destaque});

  final int valor;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: destaque ? douradoClaro : fundo,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$valor',
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontWeight: FontWeight.w700, color: azulMarinho, fontSize: 13),
      ),
    );
  }
}

/// Marca ou desmarca a tarefa. Ao concluir, pergunta (opcionalmente) quanto
/// tempo ela levou, dado usado no gráfico "estimado x realizado".
Future<void> alternarConclusao(
    BuildContext context, WidgetRef ref, Tarefa tarefa) async {
  final repositorio = ref.read(tarefaRepositoryProvider);
  if (tarefa.concluida) {
    await repositorio.salvar(tarefa.reabrir());
    return;
  }
  final minutos = await _perguntarTempo(context, tarefa);
  await repositorio.salvar(tarefa.concluir(
    ref.read(relogioProvider)(),
    minutosRealizados: minutos,
  ));
}

Future<int?> _perguntarTempo(BuildContext context, Tarefa tarefa) =>
    showDialog<int?>(
      context: context,
      builder: (_) => _DialogoTempoRealizado(tarefa: tarefa),
    );

/// O diálogo é dono do próprio controlador de texto. Uma versão anterior
/// descartava o controlador logo que o diálogo era fechado, mas a animação
/// de saída ainda o usava, o que gerava erro (falha encontrada pelo teste
/// "concluir tarefa atualiza o progresso em tempo real").
class _DialogoTempoRealizado extends StatefulWidget {
  const _DialogoTempoRealizado({required this.tarefa});
  final Tarefa tarefa;

  @override
  State<_DialogoTempoRealizado> createState() => _DialogoTempoRealizadoState();
}

class _DialogoTempoRealizadoState extends State<_DialogoTempoRealizado> {
  late final _controle = TextEditingController(
      text: widget.tarefa.minutosEstimados?.toString() ?? '');

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  int? _lerValor() {
    final v = int.tryParse(_controle.text.trim());
    return (v != null && v > 0 && v <= 1440) ? v : null;
  }

  @override
  Widget build(BuildContext context) {
    final estimado = widget.tarefa.minutosEstimados;
    return AlertDialog(
      title: const Text('Tarefa concluída!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            estimado == null
                ? 'Quanto tempo ela levou? (opcional)'
                : 'Você estimou ${duracao(estimado)}. '
                    'Quanto tempo levou de verdade? (opcional)',
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('campo-tempo-realizado'),
            controller: _controle,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Minutos',
              suffixText: 'min',
            ),
            onSubmitted: (_) => Navigator.pop(context, _lerValor()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Pular'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _lerValor()),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
