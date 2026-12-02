import 'package:flutter_test/flutter_test.dart';
import 'package:na_validade/utils.dart';

void main() {
  test('formata CNPJ', () {
    expect(formatarCnpj('12345678000190'), '12.345.678/0001-90');
  });

  test('mantém só números', () {
    expect(soNumeros('12.345.678/0001-90'), '12345678000190');
  });

  test('formata data', () {
    expect(formatarData(DateTime(2026, 12, 2)), '02/12/2026');
  });

  test('conta dias até a data', () {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    expect(diasAte(hoje), 0);
    expect(diasAte(DateTime(hoje.year, hoje.month, hoje.day + 3)), 3);
    expect(diasAte(DateTime(hoje.year, hoje.month, hoje.day - 1)), -1);
  });
}
