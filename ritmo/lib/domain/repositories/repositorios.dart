import '../entities/evento_de_calendario.dart';
import '../entities/tarefa.dart';
import '../entities/usuario.dart';

// Contratos (padrão Repository, Fowler 2002) que a camada de dados precisa
// cumprir. O domínio e as telas só conhecem estas interfaces; trocar a
// implementação em memória pelo Firebase não muda nenhuma regra de negócio.

abstract interface class AutenticacaoRepository {
  /// Emite o usuário logado, ou null quando não há sessão.
  Stream<Usuario?> observarUsuario();

  Future<void> entrar({required String email, required String senha});

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  });

  Future<void> sair();
}

abstract interface class TarefaRepository {
  /// Fluxo contínuo: emite a lista inteira sempre que algo muda.
  Stream<List<Tarefa>> observarTarefas();

  /// Cria ou atualiza (pelo id).
  Future<void> salvar(Tarefa tarefa);

  Future<void> excluir(String id);
}

abstract interface class EventoRepository {
  Stream<List<EventoDeCalendario>> observarEventos();

  Future<void> salvar(EventoDeCalendario evento);

  Future<void> excluir(String id);
}

/// Erro de regra de negócio com mensagem pronta para exibir ao usuário.
class FalhaDeAutenticacao implements Exception {
  const FalhaDeAutenticacao(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}
