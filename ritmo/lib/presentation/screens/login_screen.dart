import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tema.dart';
import '../../core/validadores.dart';
import '../../data/memoria/dados_de_exemplo.dart';
import '../../domain/repositories/repositorios.dart';
import '../../state/providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  bool _modoCadastro = false;
  bool _enviando = false;
  bool _senhaVisivel = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() => _erro = null);
    if (!_form.currentState!.validate()) return;

    setState(() => _enviando = true);
    final auth = ref.read(autenticacaoRepositoryProvider);
    try {
      if (_modoCadastro) {
        await auth.cadastrar(
          nome: sanitizar(_nome.text),
          email: _email.text.trim(),
          senha: _senha.text,
        );
      } else {
        await auth.entrar(email: _email.text.trim(), senha: _senha.text);
      }
      // A PortaDeEntrada troca de tela sozinha quando a sessão muda.
    } on FalhaDeAutenticacao catch (falha) {
      setState(() => _erro = falha.mensagem);
    } catch (_) {
      setState(() => _erro = 'Algo deu errado. Tente novamente.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _preencherDemo() {
    setState(() {
      _modoCadastro = false;
      _erro = null;
      _email.text = emailDemo;
      _senha.text = senhaDemo;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: azulMarinho,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Text('Ritmo',
                    style: texto.displaySmall?.copyWith(
                        color: dourado, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  'Sua rotina docente em um só lugar.',
                  style: texto.bodyLarge?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(_modoCadastro ? 'Criar conta' : 'Entrar',
                              style: texto.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 20),
                          if (_modoCadastro) ...[
                            TextFormField(
                              key: const Key('campo-nome'),
                              controller: _nome,
                              decoration:
                                  const InputDecoration(labelText: 'Nome'),
                              textInputAction: TextInputAction.next,
                              validator: validarNome,
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            key: const Key('campo-email'),
                            controller: _email,
                            decoration:
                                const InputDecoration(labelText: 'E-mail'),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: validarEmail,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const Key('campo-senha'),
                            controller: _senha,
                            obscureText: !_senhaVisivel,
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              suffixIcon: IconButton(
                                tooltip: _senhaVisivel
                                    ? 'Ocultar senha'
                                    : 'Mostrar senha',
                                icon: Icon(_senhaVisivel
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                                onPressed: () => setState(
                                    () => _senhaVisivel = !_senhaVisivel),
                              ),
                            ),
                            validator: validarSenha,
                            onFieldSubmitted: (_) => _enviar(),
                          ),
                          if (_erro != null) ...[
                            const SizedBox(height: 14),
                            Text(_erro!,
                                style: TextStyle(color: Colors.red.shade700)),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const Key('botao-entrar'),
                            onPressed: _enviando ? null : _enviar,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: _enviando
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : Text(_modoCadastro ? 'Criar conta' : 'Entrar'),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => setState(() {
                              _modoCadastro = !_modoCadastro;
                              _erro = null;
                            }),
                            child: Text(_modoCadastro
                                ? 'Já tenho conta'
                                : 'Ainda não tenho conta'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _preencherDemo,
                  icon: const Icon(Icons.play_circle_outline, color: dourado),
                  label: const Text('Usar conta de demonstração',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
