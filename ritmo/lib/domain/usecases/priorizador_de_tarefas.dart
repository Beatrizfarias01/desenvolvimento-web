import '../entities/importancia.dart';
import '../entities/quadrante.dart';
import '../entities/tarefa.dart';

/// Regra de negócio central do Ritmo: decide o que o professor deve fazer
/// primeiro.
///
/// Combina dois fatores, como descrito na seção 3.4 do Bloco 2:
/// - urgência: quão perto está o prazo (calculada pelo sistema);
/// - importância: baixa, média ou alta (definida pelo usuário).
///
/// A classe não conhece Flutter nem Firebase, por isso pode ser testada
/// isoladamente (test/domain/priorizador_de_tarefas_test.dart).
class PriorizadorDeTarefas {
  const PriorizadorDeTarefas({this.diasParaSerUrgente = 3});

  /// Uma tarefa é urgente quando faltam até este número de dias para o
  /// prazo (inclui tarefas atrasadas).
  final int diasParaSerUrgente;

  static const double _pesoImportancia = 0.6;
  static const double _pesoUrgencia = 0.4;

  /// Dias de calendário entre hoje e o prazo. Negativo significa atraso.
  /// Retorna null quando a tarefa não tem prazo.
  int? diasAtePrazo(Tarefa tarefa, DateTime agora) {
    final prazo = tarefa.prazo;
    if (prazo == null) return null;
    // Compara só as datas (sem horas), em UTC para não sofrer com
    // mudanças de horário de verão.
    final hoje = DateTime.utc(agora.year, agora.month, agora.day);
    final diaDoPrazo = DateTime.utc(prazo.year, prazo.month, prazo.day);
    return diaDoPrazo.difference(hoje).inDays;
  }

  /// Fator de urgência entre 0 e 1. Quanto mais perto do prazo, maior.
  double fatorUrgencia(Tarefa tarefa, DateTime agora) {
    final dias = diasAtePrazo(tarefa, agora);
    if (dias == null) return 0.1;
    if (dias <= 0) return 1.0; // vence hoje ou já atrasou
    if (dias == 1) return 0.9;
    if (dias <= 3) return 0.75;
    if (dias <= 7) return 0.5;
    if (dias <= 14) return 0.25;
    return 0.1;
  }

  /// Pontuação de 0 a 100 exibida no cartão da tarefa.
  int pontuacao(Tarefa tarefa, DateTime agora) {
    final valor = _pesoImportancia * tarefa.importancia.peso +
        _pesoUrgencia * fatorUrgencia(tarefa, agora);
    return (valor * 100).round();
  }

  bool ehUrgente(Tarefa tarefa, DateTime agora) {
    final dias = diasAtePrazo(tarefa, agora);
    return dias != null && dias <= diasParaSerUrgente;
  }

  /// Média e alta contam como "importante"; baixa não.
  bool ehImportante(Tarefa tarefa) => tarefa.importancia != Importancia.baixa;

  Quadrante quadrante(Tarefa tarefa, DateTime agora) {
    final urgente = ehUrgente(tarefa, agora);
    final importante = ehImportante(tarefa);
    if (urgente && importante) return Quadrante.fazerAgora;
    if (importante) return Quadrante.planejar;
    if (urgente) return Quadrante.delegar;
    return Quadrante.reavaliar;
  }

  /// Ordena as tarefas para exibição:
  /// 1. pendentes antes de concluídas;
  /// 2. entre pendentes, pela ordem dos quadrantes (Q1, Q2, Q3, Q4);
  /// 3. dentro do mesmo quadrante, pela maior pontuação;
  /// 4. empate: prazo mais próximo primeiro, depois ordem alfabética.
  /// Concluídas ficam no fim, da mais recente para a mais antiga.
  List<Tarefa> ordenar(Iterable<Tarefa> tarefas, DateTime agora) {
    final pendentes = tarefas.where((t) => !t.concluida).toList()
      ..sort((a, b) => _compararPendentes(a, b, agora));
    final concluidas = tarefas.where((t) => t.concluida).toList()
      ..sort((a, b) {
        final da = a.concluidaEm ?? a.criadaEm;
        final db = b.concluidaEm ?? b.criadaEm;
        return db.compareTo(da);
      });
    return [...pendentes, ...concluidas];
  }

  int _compararPendentes(Tarefa a, Tarefa b, DateTime agora) {
    final porQuadrante =
        quadrante(a, agora).index.compareTo(quadrante(b, agora).index);
    if (porQuadrante != 0) return porQuadrante;

    final porPontuacao = pontuacao(b, agora).compareTo(pontuacao(a, agora));
    if (porPontuacao != 0) return porPontuacao;

    final pa = a.prazo, pb = b.prazo;
    if (pa != null && pb != null) {
      final porPrazo = pa.compareTo(pb);
      if (porPrazo != 0) return porPrazo;
    } else if (pa != null) {
      return -1;
    } else if (pb != null) {
      return 1;
    }
    return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
  }

  /// Frase curta que explica a posição da tarefa na fila, por exemplo
  /// "Vence amanhã · impacto alto". É a versão concreta da sugestão
  /// "prazo próximo e impacto alto" esboçada no Bloco 1.
  String motivo(Tarefa tarefa, DateTime agora) {
    final dias = diasAtePrazo(tarefa, agora);
    final String prazo;
    if (dias == null) {
      prazo = 'Sem prazo';
    } else if (dias < 0) {
      prazo = 'Atrasada há ${-dias} ${-dias == 1 ? 'dia' : 'dias'}';
    } else if (dias == 0) {
      prazo = 'Vence hoje';
    } else if (dias == 1) {
      prazo = 'Vence amanhã';
    } else {
      prazo = 'Prazo em $dias dias';
    }
    return '$prazo · impacto ${tarefa.importancia.impacto}';
  }
}
