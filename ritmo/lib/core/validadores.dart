// Validações de formulário (conteúdo da aula 13: validação e sanitização
// de entradas). Cada função devolve a mensagem de erro ou null quando o
// valor é válido, que é o formato esperado por `TextFormField.validator`.

final _formatoEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

String? validarEmail(String? valor) {
  final email = valor?.trim() ?? '';
  if (email.isEmpty) return 'Informe seu e-mail.';
  if (!_formatoEmail.hasMatch(email)) return 'E-mail inválido.';
  return null;
}

String? validarSenha(String? valor) {
  final senha = valor ?? '';
  if (senha.isEmpty) return 'Informe sua senha.';
  if (senha.length < 6) return 'A senha precisa ter pelo menos 6 caracteres.';
  return null;
}

String? validarNome(String? valor) {
  final nome = valor?.trim() ?? '';
  if (nome.length < 2) return 'Informe seu nome.';
  if (nome.length > 60) return 'Use no máximo 60 caracteres.';
  return null;
}

String? validarTitulo(String? valor) {
  final titulo = valor?.trim() ?? '';
  if (titulo.isEmpty) return 'Dê um título.';
  if (titulo.length < 3) return 'Título muito curto.';
  if (titulo.length > 80) return 'Use no máximo 80 caracteres.';
  return null;
}

/// Campo opcional: vazio é válido; se preenchido, precisa ser um número
/// inteiro de minutos entre 1 e 24 horas.
String? validarMinutosOpcional(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return null;
  final minutos = int.tryParse(texto);
  if (minutos == null) return 'Use apenas números.';
  if (minutos < 1 || minutos > 1440) return 'Entre 1 e 1440 minutos.';
  return null;
}

/// Remove espaços extras e caracteres de controle antes de salvar.
String sanitizar(String valor) => valor
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .trim();
