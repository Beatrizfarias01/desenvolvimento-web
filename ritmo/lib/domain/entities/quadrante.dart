/// Os quatro quadrantes da matriz urgente/importante (Covey, 1994).
///
/// A ordem de declaração é a ordem em que aparecem na tela de tarefas:
/// primeiro o que precisa ser feito agora, por último o que pode ser
/// reavaliado.
enum Quadrante {
  fazerAgora('Urgente e importante', 'Fazer agora'),
  planejar('Importante, sem urgência', 'Planejar'),
  delegar('Urgente, pouco importante', 'Delegar ou automatizar'),
  reavaliar('Nem urgente nem importante', 'Reavaliar');

  const Quadrante(this.titulo, this.acao);

  final String titulo;
  final String acao;
}
