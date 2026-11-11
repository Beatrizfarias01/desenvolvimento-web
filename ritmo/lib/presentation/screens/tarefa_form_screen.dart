import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatacao.dart';
import '../../core/validadores.dart';
import '../../domain/entities/importancia.dart';
import '../../domain/entities/tarefa.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';

/// Abre o formulário para criar ([tarefa] null) ou editar uma tarefa.
Future<void> abrirFormularioDeTarefa(
  BuildContext context, {
  Tarefa? tarefa,
  DateTime? prazoInicial,
}) {
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => TarefaFormScreen(tarefa: tarefa, prazoInicial: prazoInicial),
  ));
}

class TarefaFormScreen extends ConsumerStatefulWidget {
  const TarefaFormScreen({super.key, this.tarefa, this.prazoInicial});

  final Tarefa? tarefa;
  final DateTime? prazoInicial;

  @override
  ConsumerState<TarefaFormScreen> createState() => _TarefaFormScreenState();
}

class _TarefaFormScreenState extends ConsumerState<TarefaFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _descricao;
  late final TextEditingController _turma;
  late final TextEditingController _minutos;
  late Importancia _importancia;
  DateTime? _prazo;

  bool get _editando => widget.tarefa != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tarefa;
    _titulo = TextEditingController(text: t?.titulo ?? '');
    _descricao = TextEditingController(text: t?.descricao ?? '');
    _turma = TextEditingController(text: t?.turma ?? '');
    _minutos =
        TextEditingController(text: t?.minutosEstimados?.toString() ?? '');
    _importancia = t?.importancia ?? Importancia.media;
    _prazo = t?.prazo ?? widget.prazoInicial;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    _turma.dispose();
    _minutos.dispose();
    super.dispose();
  }

  Future<void> _escolherPrazo() async {
    final hoje = DateUtils.dateOnly(ref.read(relogioProvider)());
    final escolhido = await showDatePicker(
      context: context,
      initialDate: _prazo ?? hoje,
      firstDate: DateTime(hoje.year - 1),
      lastDate: DateTime(hoje.year + 2),
      helpText: 'Prazo da tarefa',
    );
    if (escolhido != null) setState(() => _prazo = escolhido);
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final original = widget.tarefa;
    final turma = sanitizar(_turma.text);
    final minutos = _minutos.text.trim();

    final tarefa = Tarefa(
      id: original?.id ?? gerarId(),
      titulo: sanitizar(_titulo.text),
      descricao: sanitizar(_descricao.text),
      importancia: _importancia,
      criadaEm: original?.criadaEm ?? ref.read(relogioProvider)(),
      // Prazo guardado no fim do dia, para "vence hoje" valer até a noite.
      prazo: _prazo == null
          ? null
          : DateTime(_prazo!.year, _prazo!.month, _prazo!.day, 23, 59),
      turma: turma.isEmpty ? null : turma,
      minutosEstimados: minutos.isEmpty ? null : int.parse(minutos),
      concluida: original?.concluida ?? false,
      concluidaEm: original?.concluidaEm,
      minutosRealizados: original?.minutosRealizados,
    );

    await ref.read(tarefaRepositoryProvider).salvar(tarefa);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _excluir() async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir tarefa?',
      mensagem: '"${widget.tarefa!.titulo}" será removida. '
          'Essa ação não pode ser desfeita.',
    );
    if (!ok) return;
    await ref.read(tarefaRepositoryProvider).excluir(widget.tarefa!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final turmas = ref.watch(turmasProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar tarefa' : 'Nova tarefa'),
        actions: [
          if (_editando)
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline),
              onPressed: _excluir,
            ),
          TextButton(
            key: const Key('botao-salvar-tarefa'),
            onPressed: _salvar,
            child: const Text('Salvar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ConteudoCentralizado(
        larguraMaxima: 620,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                key: const Key('campo-titulo'),
                controller: _titulo,
                autofocus: !_editando,
                decoration: const InputDecoration(
                  labelText: 'O que precisa ser feito?',
                ),
                maxLength: 80,
                validator: validarTitulo,
              ),
              const SizedBox(height: 8),
              const Text('Importância',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SegmentedButton<Importancia>(
                segments: [
                  for (final i in Importancia.values)
                    ButtonSegment(value: i, label: Text(i.rotulo)),
                ],
                selected: {_importancia},
                onSelectionChanged: (s) =>
                    setState(() => _importancia = s.first),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.black26),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(_prazo == null
                      ? 'Sem prazo'
                      : 'Prazo: ${dataPorExtenso(_prazo!)}'),
                  subtitle: const Text('Toque para escolher a data'),
                  onTap: _escolherPrazo,
                  trailing: _prazo == null
                      ? null
                      : IconButton(
                          tooltip: 'Remover prazo',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _prazo = null),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _turma,
                decoration: const InputDecoration(
                  labelText: 'Turma ou disciplina (opcional)',
                ),
                maxLength: 40,
              ),
              if (turmas.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in turmas)
                      ActionChip(
                        label: Text(t),
                        onPressed: () => setState(() => _turma.text = t),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _minutos,
                decoration: const InputDecoration(
                  labelText: 'Tempo estimado (opcional)',
                  suffixText: 'min',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: validarMinutosOpcional,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricao,
                decoration: const InputDecoration(
                  labelText: 'Observações (opcional)',
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                maxLength: 500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
