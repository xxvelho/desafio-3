import 'dart:io';

import 'package:test/test.dart';

/// Executa o programa de verdade, digita as [linhas] e devolve o que apareceu
/// no terminal. Depois da última linha, a entrada é encerrada (como no Ctrl+D).
Future<String> executar(List<String> linhas) async {
  final processo = await Process.start(Platform.resolvedExecutable, [
    'bin/desafio_3.dart',
  ]);
  final saida = processo.stdout.transform(systemEncoding.decoder).join();
  final erros = processo.stderr.transform(systemEncoding.decoder).join();

  processo.stdin.write(linhas.map((linha) => '$linha\n').join());
  await processo.stdin.close();

  expect(await processo.exitCode, 0, reason: await erros);
  return saida;
}

void main() {
  const salario = ['1', 'Pagamento', '2.000,00', '1'];
  const mercado = ['2', 'Compra do mês', '350,50', '1'];

  test('cadastra e lista receitas e despesas', () async {
    final saida = await executar([...salario, ...mercado, '3', '0']);
    expect(saida, contains('COFRINHO'));
    expect(saida, contains('Receita cadastrada com o ID 1'));
    expect(saida, contains('Despesa cadastrada com o ID 2'));
    expect(saida, matches(r'1  Receita  Pagamento .* R\$ 2\.000,00'));
    expect(saida, matches(r'2  Despesa  Compra do mês .* -R\$ 350,50'));
    expect(saida, contains('Até a próxima'));
  });

  test('entradas inválidas não encerram o programa', () async {
    final saida = await executar([
      'x',
      '',
      '2',
      '', // descrição vazia
      'Cinema',
      'abc', // valores inválidos
      '-10',
      'Infinity',
      '40',
      '', // categorias inválidas
      '99',
      'Lazer',
      '0',
    ]);
    expect('Opção inválida'.allMatches(saida).length, 2);
    expect(saida, contains('Este campo não pode ficar vazio'));
    expect('Valor inválido'.allMatches(saida).length, 2);
    expect(saida, contains('maior que zero'));
    expect(saida, contains('A categoria não pode ficar vazia'));
    expect(saida, contains('Digite um número de 1 a 6'));
    expect(saida, contains('Despesa cadastrada com o ID 1'));
  });

  test('filtra por tipo e por categoria', () async {
    final saida = await executar([
      ...salario,
      ...mercado,
      ...['4', '1'], // receitas
      ...['4', '2'], // despesas
      ...['4', '3', 'alimentacao'],
      ...['4', '3', 'Viagem'],
      '0',
    ]);
    final telas = saida.split('>> ');
    final receitas = telas.firstWhere((t) => t.startsWith('RECEITAS'));
    final despesas = telas.firstWhere((t) => t.startsWith('DESPESAS'));
    final categoria = telas.firstWhere((t) => t.contains(': ALIMENTACAO'));
    final viagem = telas.firstWhere((t) => t.contains(': VIAGEM'));

    expect(receitas, contains('Pagamento'));
    expect(receitas, isNot(contains('Compra do mês')));
    expect(despesas, contains('Compra do mês'));
    expect(despesas, isNot(contains('Pagamento')));
    expect(categoria, contains('Registros: 1'));
    expect(viagem, contains('Nenhuma movimentação encontrada'));
  });

  test('remove só depois da confirmação e trata ID inexistente', () async {
    final saida = await executar([
      ...salario,
      ...mercado,
      ...['6', '99', '2', 'n'],
      ...['6', '2', 's'],
      '3',
      '0',
    ]);
    expect(saida, contains('Não existe movimentação com o ID 99'));
    expect(saida, contains('Nada foi removido'));
    expect(saida, contains('Saldo atual: R\$ 2.000,00'));
    expect(saida.split('>> ').last, isNot(contains('Compra do mês')));
  });

  test('resumo mostra o carregamento antes do resultado', () async {
    final saida = await executar([
      ...salario,
      ...mercado,
      ...['2', 'Viagem de férias', '1.800', 'Viagem'],
      '8',
      '0',
    ]);
    final carregando = saida.indexOf('Carregando o resumo financeiro');
    final resultado = saida.indexOf('RESUMO FINANCEIRO');
    expect(carregando, isNonNegative);
    expect(resultado, greaterThan(carregando));

    final resumo = saida.substring(resultado);
    expect(resumo, matches(r'Receitas +R\$ 2\.000,00'));
    expect(resumo, matches(r'Despesas +R\$ 2\.150,50'));
    expect(resumo, matches(r'Saldo +-R\$ 150,50'));
    expect(resumo, matches(r'Viagem +R\$ 1\.800,00'));
    expect(resumo, matches(r'Alimentação +R\$ 350,50'));
  });

  test('edita e mantém o que ficou em branco', () async {
    final saida = await executar([
      ...mercado,
      ...['5', '1', '', 'abc', '400', ''],
      '3',
      '0',
    ]);
    expect(saida, contains('Valor inválido'));
    expect(
      saida,
      contains('Despesa 1 atualizada: Compra do mês, R\$ 400,00 em'),
    );
    expect(saida.split('>> ').last, contains('-R\$ 400,00'));
  });

  test('avisa quando a categoria passa do limite', () async {
    final saida = await executar([
      ...['7', '1', 'Lazer', '100'],
      ...['2', 'Cinema', '100', 'lazer'], // igual ao limite: sem aviso
      ...['2', 'Show', '50,25', 'lazer'],
      '8',
      ...['7', '2', '1'],
      ...['2', 'Parque', '10', 'lazer'], // sem limite: sem aviso
      '0',
    ]);
    expect(saida, contains('Limite de Lazer: R\$ 100,00'));
    expect('passou do limite'.allMatches(saida).length, 1);
    expect(saida, contains('Lazer passou do limite em R\$ 50,25'));
    expect(saida, matches(r'Lazer +R\$ 150,25  \(limite: R\$ 100,00\)'));
    expect(saida, contains('Limite de Lazer removido'));
  });

  test('encerra com mensagem quando a entrada acaba no meio', () async {
    final saida = await executar(['1', 'Pagamento']);
    expect(saida, contains('Entrada encerrada'));
    expect(saida, contains('Até a próxima'));
  });
}
