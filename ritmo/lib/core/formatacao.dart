// Formatação de datas em português sem depender de pacotes externos.

const _meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

const _diasDaSemana = [
  'segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo',
];

/// Rótulos curtos para o cabeçalho do calendário (segunda a domingo).
const diasDaSemanaCurtos = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

/// "08:00"
String hora(DateTime d) => '${_doisDigitos(d.hour)}:${_doisDigitos(d.minute)}';

/// "11/11"
String diaMes(DateTime d) => '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}';

/// "novembro de 2026"
String mesAno(DateTime d) => '${_meses[d.month - 1]} de ${d.year}';

/// "quarta, 11 de novembro"
String dataPorExtenso(DateTime d) =>
    '${_diasDaSemana[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}';

/// "1h30", "45 min"
String duracao(int minutos) {
  if (minutos < 60) return '$minutos min';
  final h = minutos ~/ 60;
  final m = minutos % 60;
  return m == 0 ? '${h}h' : '${h}h${_doisDigitos(m)}';
}

int _contador = 0;

/// Identificador local. No Firestore o id do documento é gerado pelo
/// próprio banco; aqui basta ser único dentro da sessão.
String gerarId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_contador++}';
