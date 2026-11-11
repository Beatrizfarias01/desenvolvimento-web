/// Compromisso com hora marcada: aula, reunião, atendimento, conselho de classe.
class EventoDeCalendario {
  const EventoDeCalendario({
    required this.id,
    required this.titulo,
    required this.inicio,
    required this.fim,
    this.turma,
    this.local,
  });

  final String id;
  final String titulo;
  final DateTime inicio;
  final DateTime fim;
  final String? turma;
  final String? local;

  Duration get duracao => fim.difference(inicio);

  /// Move o evento para outro dia mantendo horário e duração.
  /// Usado pelo arrastar-e-soltar do calendário.
  EventoDeCalendario moverParaDia(DateTime dia) {
    final novoInicio = DateTime(
      dia.year,
      dia.month,
      dia.day,
      inicio.hour,
      inicio.minute,
    );
    return EventoDeCalendario(
      id: id,
      titulo: titulo,
      inicio: novoInicio,
      fim: novoInicio.add(duracao),
      turma: turma,
      local: local,
    );
  }
}
