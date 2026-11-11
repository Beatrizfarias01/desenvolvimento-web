import 'package:flutter/material.dart';

import '../../app/tema.dart';

/// Limita a largura do conteúdo em telas grandes (navegador no desktop)
/// e mantém a leitura confortável no celular.
class ConteudoCentralizado extends StatelessWidget {
  const ConteudoCentralizado({
    super.key,
    required this.child,
    this.larguraMaxima = 760,
  });

  final Widget child;
  final double larguraMaxima;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: larguraMaxima),
        child: child,
      ),
    );
  }
}

class TituloDeSecao extends StatelessWidget {
  const TituloDeSecao(this.texto, {super.key, this.cor, this.trailing});

  final String texto;
  final Color? cor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cor ?? azulMarinho,
                  ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class EstadoVazio extends StatelessWidget {
  const EstadoVazio({super.key, required this.icone, required this.mensagem});

  final IconData icone;
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Icon(icone, size: 36, color: cinzaTexto.withValues(alpha: 0.6)),
          const SizedBox(height: 8),
          Text(mensagem,
              textAlign: TextAlign.center,
              style: const TextStyle(color: cinzaTexto)),
        ],
      ),
    );
  }
}

/// Pede confirmação antes de uma ação destrutiva
/// (heurística de Nielsen: prevenção de erros).
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String acao = 'Excluir',
}) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
          onPressed: () => Navigator.pop(context, true),
          child: Text(acao),
        ),
      ],
    ),
  );
  return resposta ?? false;
}

void avisar(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}
