/// Mantém só os números de um texto (ex.: CNPJ com pontos e barra).
String soNumeros(String texto) => texto.replaceAll(RegExp(r'\D'), '');

/// 12345678000190 -> 12.345.678/0001-90
String formatarCnpj(String numeros) {
  if (numeros.length != 14) return numeros;
  return '${numeros.substring(0, 2)}.${numeros.substring(2, 5)}.'
      '${numeros.substring(5, 8)}/${numeros.substring(8, 12)}-${numeros.substring(12)}';
}

/// DateTime -> "12/12/2026"
String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}

/// DateTime -> "2026-12-12" (formato usado para salvar)
String dataParaTexto(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '${data.year}-$mes-$dia';
}

/// Dias entre hoje e a data. Negativo = já passou.
int diasAte(DateTime data) {
  final agora = DateTime.now();
  final hoje = DateTime.utc(agora.year, agora.month, agora.day);
  final alvo = DateTime.utc(data.year, data.month, data.day);
  return alvo.difference(hoje).inDays;
}
