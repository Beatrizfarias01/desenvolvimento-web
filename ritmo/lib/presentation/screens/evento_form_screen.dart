import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatacao.dart';
import '../../core/validadores.dart';
import '../../domain/entities/evento_de_calendario.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';

Future<void> abrirFormularioDeEvento(
  BuildContext context, {
  EventoDeCalendario? evento,
  DateTime? dia,
}) {
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => EventoFormScreen(evento: evento, diaInicial: dia),
  ));
}

class EventoFormScreen extends ConsumerStatefulWidget {
  const EventoFormScreen({super.key, this.evento, this.diaInicial});

  final EventoDeCalendario? evento;
  final DateTime? diaInicial;

  @override
  ConsumerState<EventoFormScreen> createState() => _EventoFormScreenState();
}

class _EventoFormScreenState extends ConsumerState<EventoFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _local;
  late final TextEditingController _turma;
  late DateTime _dia;
  late TimeOfDay _inicio;
  late TimeOfDay _fim;
  String? _erroHorario;

  bool get _editando => widget.evento != null;

  @override
  void initState() {
    super.initState();
    final e = widget.evento;
    _titulo = TextEditingController(text: e?.titulo ?? '');
    _local = TextEditingController(text: e?.local ?? '');
    _turma = TextEditingController(text: e?.turma ?? '');
    _dia = DateUtils.dateOnly(
        e?.inicio ?? widget.diaInicial ?? ref.read(relogioProvider)());
    _inicio = e == null
        ? const TimeOfDay(hour: 8, minute: 0)
        : TimeOfDay.fromDateTime(e.inicio);
    _fim = e == null
        ? const TimeOfDay(hour: 9, minute: 0)
        : TimeOfDay.fromDateTime(e.fim);
  }

  @override
  void dispose() {
    _titulo.dispose();
    _local.dispose();
    _turma.dispose();
    super.dispose();
  }

  DateTime _combinar(TimeOfDay h) =>
      DateTime(_dia.year, _dia.month, _dia.day, h.hour, h.minute);

  Future<void> _salvar() async {
    final inicio = _combinar(_inicio);
    final fim = _combinar(_fim);
    setState(() => _erroHorario =
        fim.isAfter(inicio) ? null : 'O término precisa ser depois do início.');
    final formularioOk = _form.currentState!.validate();
    if (!formularioOk || _erroHorario != null) return;

    final local = sanitizar(_local.text);
    final turma = sanitizar(_turma.text);
    await ref.read(eventoRepositoryProvider).salvar(EventoDeCalendario(
          id: widget.evento?.id ?? gerarId(),
          titulo: sanitizar(_titulo.text),
          inicio: inicio,
          fim: fim,
          local: local.isEmpty ? null : local,
          turma: turma.isEmpty ? null : turma,
        ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _excluir() async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir compromisso?',
      mensagem: '"${widget.evento!.titulo}" será removido da agenda.',
    );
    if (!ok) return;
    await ref.read(eventoRepositoryProvider).excluir(widget.evento!.id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _escolherDia() async {
    final escolhido = await showDatePicker(
      context: context,
      initialDate: _dia,
      firstDate: DateTime(_dia.year - 1),
      lastDate: DateTime(_dia.year + 2),
    );
    if (escolhido != null) setState(() => _dia = escolhido);
  }

  Future<void> _escolherHora({required bool inicio}) async {
    final escolhida = await showTimePicker(
      context: context,
      initialTime: inicio ? _inicio : _fim,
    );
    if (escolhida == null) return;
    setState(() {
      if (inicio) {
        // Mantém a duração ao mudar o início.
        final duracao = (_fim.hour * 60 + _fim.minute) -
            (_inicio.hour * 60 + _inicio.minute);
        _inicio = escolhida;
        final fimMin = (escolhida.hour * 60 + escolhida.minute + duracao)
            .clamp(0, 23 * 60 + 59);
        _fim = TimeOfDay(hour: fimMin ~/ 60, minute: fimMin % 60);
      } else {
        _fim = escolhida;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final borda = RoundedRectangleBorder(
      side: const BorderSide(color: Colors.black26),
      borderRadius: BorderRadius.circular(4),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar compromisso' : 'Novo compromisso'),
        actions: [
          if (_editando)
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline),
              onPressed: _excluir,
            ),
          TextButton(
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
                controller: _titulo,
                autofocus: !_editando,
                decoration: const InputDecoration(labelText: 'Compromisso'),
                maxLength: 80,
                validator: validarTitulo,
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: borda,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.event),
                      title: Text(dataPorExtenso(_dia)),
                      onTap: _escolherDia,
                    ),
                    const Divider(height: 1),
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            leading: const Icon(Icons.schedule),
                            title: Text('Início ${_inicio.format(context)}'),
                            onTap: () => _escolherHora(inicio: true),
                          ),
                        ),
                        Expanded(
                          child: ListTile(
                            title: Text('Término ${_fim.format(context)}'),
                            onTap: () => _escolherHora(inicio: false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_erroHorario != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Text(_erroHorario!,
                      style: TextStyle(color: Colors.red.shade700)),
                ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _local,
                decoration: const InputDecoration(labelText: 'Local (opcional)'),
                maxLength: 60,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _turma,
                decoration: const InputDecoration(labelText: 'Turma (opcional)'),
                maxLength: 40,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
