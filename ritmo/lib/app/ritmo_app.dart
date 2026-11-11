import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/screens/home_shell.dart';
import '../presentation/screens/login_screen.dart';
import '../state/providers.dart';
import 'tema.dart';

class RitmoApp extends StatelessWidget {
  const RitmoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ritmo',
      debugShowCheckedModeBanner: false,
      theme: temaRitmo(),
      // Seletores de data e hora em português.
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const PortaDeEntrada(),
    );
  }
}

/// Decide entre login e área logada observando a sessão do usuário.
/// Quando o usuário sai, o app volta sozinho para o login.
class PortaDeEntrada extends ConsumerWidget {
  const PortaDeEntrada({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioProvider);
    return usuario.when(
      data: (u) => u == null ? const LoginScreen() : const HomeShell(),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (erro, _) => Scaffold(
        body: Center(child: Text('Não foi possível iniciar: $erro')),
      ),
    );
  }
}
