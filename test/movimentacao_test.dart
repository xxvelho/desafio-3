import 'package:desafio_3/desafio_3.dart';
import 'package:test/test.dart';

Movimentacao criar({
  String descricao = 'Mercado',
  double valor = 50,
  String categoria = 'Alimentação',
}) => Movimentacao(
  id: 1,
  descricao: descricao,
  valor: valor,
  tipo: TipoMovimentacao.despesa,
  categoria: categoria,
);

void main() {
  test('guarda os dados e tira espaços das pontas', () {
    final m = criar(descricao: '  Mercado ', categoria: ' Alimentação  ');
    expect(m.descricao, 'Mercado');
    expect(m.categoria, 'Alimentação');
    expect(m.centavos, 5000);
    expect(m.ehReceita, isFalse);
  });

  test('recusa descrição e categoria vazias', () {
    expect(() => criar(descricao: '   '), throwsA(isA<ErroFinanceiro>()));
    expect(() => criar(categoria: ''), throwsA(isA<ErroFinanceiro>()));
  });

  test('recusa valores que não são positivos e finitos', () {
    for (final valor in [
      0.0,
      -10.0,
      0.001,
      double.nan,
      double.infinity,
      double.negativeInfinity,
      1e300,
    ]) {
      expect(() => criar(valor: valor), throwsA(isA<ErroFinanceiro>()));
    }
  });
}
