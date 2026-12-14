import 'package:desafio_3/desafio_3.dart';
import 'package:test/test.dart';

void main() {
  group('lerValor', () {
    test('aceita os jeitos comuns de digitar um valor', () {
      expect(lerValor('50'), 50);
      expect(lerValor(' 1250,90 '), 1250.90);
      expect(lerValor('1250.90'), 1250.90);
      expect(lerValor('1.250,90'), 1250.90);
      expect(lerValor('R\$ 12,5'), 12.5);
      expect(lerValor('r\$1.000.000'), 1000000);
    });

    test('ponto seguido de três dígitos é separador de milhar', () {
      expect(lerValor('1.500'), 1500);
    });

    test('recusa o que não é número', () {
      for (final entrada in [
        '',
        '   ',
        'abc',
        '12a',
        '12 50',
        '1,2,3',
        '1.23.4',
        '10,999',
        '0.500',
        '1e5',
        'NaN',
        'Infinity',
      ]) {
        expect(
          () => lerValor(entrada),
          throwsA(isA<ErroFinanceiro>()),
          reason: 'entrada: "$entrada"',
        );
      }
    });

    test('recusa zero, negativos e números grandes demais', () {
      for (final entrada in ['0', '0,00', '-10', '-1.500,00', '9' * 400]) {
        expect(() => lerValor(entrada), throwsA(isA<ErroFinanceiro>()));
      }
    });
  });

  group('formatarReais', () {
    test('usa duas casas decimais e separador de milhar', () {
      expect(formatarReais(0), 'R\$ 0,00');
      expect(formatarReais(5.5), 'R\$ 5,50');
      expect(formatarReais(999), 'R\$ 999,00');
      expect(formatarReais(1234.5), 'R\$ 1.234,50');
      expect(formatarReais(1000000), 'R\$ 1.000.000,00');
    });

    test('mostra o sinal em valores negativos', () {
      expect(formatarReais(-1234.5), '-R\$ 1.234,50');
      expect(formatarReais(-0.001), 'R\$ 0,00');
    });
  });
}
