import 'dart:async';

import '../../domain/entities/evento_de_calendario.dart';
import '../../domain/entities/tarefa.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/repositorios.dart';

/// Coleção genérica em memória que imita o comportamento de um listener do
/// Firestore: quem se inscreve recebe o estado atual na hora e depois
/// recebe uma lista nova a cada alteração.
class _ColecaoReativa<T> {
  _ColecaoReativa(Iterable<T> iniciais, this._idDe) {
    for (final item in iniciais) {
      _itens[_idDe(item)] = item;
    }
  }

  final String Function(T) _idDe;
  final Map<String, T> _itens = {};
  final StreamController<List<T>> _mudancas =
      StreamController<List<T>>.broadcast();

  List<T> get _retrato => List.unmodifiable(_itens.values);

  Stream<List<T>> observar() async* {
    yield _retrato;
    yield* _mudancas.stream;
  }

  void salvar(T item) {
    _itens[_idDe(item)] = item;
    _mudancas.add(_retrato);
  }

  void excluir(String id) {
    _itens.remove(id);
    _mudancas.add(_retrato);
  }
}

class TarefaRepositoryEmMemoria implements TarefaRepository {
  TarefaRepositoryEmMemoria([Iterable<Tarefa> iniciais = const []])
      : _colecao = _ColecaoReativa(iniciais, (t) => t.id);

  final _ColecaoReativa<Tarefa> _colecao;

  @override
  Stream<List<Tarefa>> observarTarefas() => _colecao.observar();

  @override
  Future<void> salvar(Tarefa tarefa) async => _colecao.salvar(tarefa);

  @override
  Future<void> excluir(String id) async => _colecao.excluir(id);
}

class EventoRepositoryEmMemoria implements EventoRepository {
  EventoRepositoryEmMemoria([Iterable<EventoDeCalendario> iniciais = const []])
      : _colecao = _ColecaoReativa(iniciais, (e) => e.id);

  final _ColecaoReativa<EventoDeCalendario> _colecao;

  @override
  Stream<List<EventoDeCalendario>> observarEventos() => _colecao.observar();

  @override
  Future<void> salvar(EventoDeCalendario evento) async =>
      _colecao.salvar(evento);

  @override
  Future<void> excluir(String id) async => _colecao.excluir(id);
}

/// Autenticação simulada para desenvolvimento e demonstração. Aplica as
/// mesmas validações que o Firebase Authentication aplicaria (e-mail já
/// cadastrado, senha incorreta), mas guarda tudo só enquanto o app está
/// aberto.
class AutenticacaoRepositoryEmMemoria implements AutenticacaoRepository {
  AutenticacaoRepositoryEmMemoria({Map<String, ({String nome, String senha})>? contas})
      : _contas = {...?contas};

  final Map<String, ({String nome, String senha})> _contas;
  Usuario? _atual;
  final StreamController<Usuario?> _mudancas =
      StreamController<Usuario?>.broadcast();

  @override
  Stream<Usuario?> observarUsuario() async* {
    yield _atual;
    yield* _mudancas.stream;
  }

  @override
  Future<void> entrar({required String email, required String senha}) async {
    final chave = email.trim().toLowerCase();
    final conta = _contas[chave];
    if (conta == null || conta.senha != senha) {
      throw const FalhaDeAutenticacao('E-mail ou senha incorretos.');
    }
    _definir(Usuario(id: chave, nome: conta.nome, email: chave));
  }

  @override
  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final chave = email.trim().toLowerCase();
    if (_contas.containsKey(chave)) {
      throw const FalhaDeAutenticacao('Já existe uma conta com este e-mail.');
    }
    _contas[chave] = (nome: nome.trim(), senha: senha);
    _definir(Usuario(id: chave, nome: nome.trim(), email: chave));
  }

  @override
  Future<void> sair() async => _definir(null);

  void _definir(Usuario? usuario) {
    _atual = usuario;
    _mudancas.add(usuario);
  }
}
