import 'package:flutter_test/flutter_test.dart';
import '../lib/reply.dart';

void main() {
  test('normaliza espaços, hífen e caixa', () {
    expect(reply(' a- 12 '), 'Senha A12. Guichê 3.');
  });
  test('distingue espera de chamada', () {
    expect(reply('B20'), contains('Aguarde'));
  });
  test('não repete entrada desconhecida', () {
    expect(reply('nome'), startsWith('Senha desconhecida'));
    expect(reply(''), reply('nome'));
  });
}
