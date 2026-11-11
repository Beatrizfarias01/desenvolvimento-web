import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../state/providers.dart';
import '../widgets/comuns.dart';
import 'home_shell.dart';

class ConfiguracoesScreen extends ConsumerWidget {
  const ConfiguracoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioProvider).valueOrNull;
    final origem = ref.watch(origemDosDadosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ConteudoCentralizado(
        larguraMaxima: 620,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 0,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: azulMarinho,
                  foregroundColor: dourado,
                  child: Text(
                      (usuario?.nome.isNotEmpty ?? false) ? usuario!.nome[0] : '?'),
                ),
                title: Text(usuario?.nome ?? ''),
                subtitle: Text(usuario?.email ?? ''),
              ),
            ),
            const TituloDeSecao('Dados'),
            Card(
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.cloud_done_outlined),
                title: const Text('Origem dos dados'),
                subtitle: Text(origem),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Sair da conta'),
              onPressed: () async {
                final ok = await confirmar(
                  context,
                  titulo: 'Sair da conta?',
                  mensagem: 'Você voltará para a tela de login.',
                  acao: 'Sair',
                );
                if (!ok) return;
                ref.read(abaAtualProvider.notifier).state = 0;
                await ref.read(autenticacaoRepositoryProvider).sair();
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
