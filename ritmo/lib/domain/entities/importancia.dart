/// Grau de importância que o próprio professor atribui à tarefa.
///
/// O [peso] entra no cálculo da pontuação de prioridade
/// (ver `PriorizadorDeTarefas`).
enum Importancia {
  baixa('Baixa', 'baixo', 0.2),
  media('Média', 'médio', 0.6),
  alta('Alta', 'alto', 1.0);

  const Importancia(this.rotulo, this.impacto, this.peso);

  /// "Importância alta"
  final String rotulo;

  /// "impacto alto" (concordância no masculino)
  final String impacto;
  final double peso;
}
