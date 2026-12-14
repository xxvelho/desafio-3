import 'package:desafio_3/desafio_3.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiro gerenciador;

  Movimentacao receita(
    double valor, [
    String categoria = 'Salário',
    String descricao = 'Receita de teste',
  ]) => gerenciador.cadastrar(
    descricao: descricao,
    valor: valor,
    tipo: TipoMovimentacao.receita,
    categoria: categoria,
  );

  Movimentacao despesa(
    double valor, [
    String categoria = 'Alimentação',
    String descricao = 'Despesa de teste',
  ]) => gerenciador.cadastrar(
    descricao: descricao,
    valor: valor,
    tipo: TipoMovimentacao.despesa,
    categoria: categoria,
  );

  setUp(() => gerenciador = GerenciadorFinanceiro());

  group('cadastro', () {
    test('guarda as movimentações com identificadores únicos', () {
      receita(2000);
      despesa(150);
      despesa(80, 'Lazer');
      expect(gerenciador.movimentacoes.map((m) => m.id), [1, 2, 3]);
    });

    test('dados inválidos não são guardados nem gastam um id', () {
      expect(() => despesa(-5), throwsA(isA<ErroFinanceiro>()));
      expect(() => despesa(5, '  '), throwsA(isA<ErroFinanceiro>()));
      expect(() => despesa(5, 'Lazer', ''), throwsA(isA<ErroFinanceiro>()));
      expect(gerenciador.movimentacoes, isEmpty);
      expect(despesa(5).id, 1);
    });

    test('a lista não pode ser alterada por fora', () {
      receita(10);
      expect(() => gerenciador.movimentacoes.clear(), throwsUnsupportedError);
    });

    test('a mesma categoria escrita de outro jeito cai no mesmo grupo', () {
      despesa(10, 'alimentacao');
      despesa(20, ' ALIMENTAÇÃO ');
      despesa(5, 'pet  shop');
      despesa(5, 'Pet Shop');
      expect(gerenciador.gastosPorCategoria(), {
        'Alimentação': 30.0,
        'Pet shop': 10.0,
      });
    });
  });

  test('categorias do cadastro juntam as sugeridas e as do usuário', () {
    despesa(10, 'Pets');
    despesa(10, 'Lazer');
    receita(10, 'Bolsa');

    final opcoes = gerenciador.categoriasPara(TipoMovimentacao.despesa);
    expect(opcoes.where((c) => c == 'Lazer').length, 1);
    expect(opcoes, contains('Pets'));
    expect(opcoes, isNot(contains('Bolsa')));
  });

  group('filtros', () {
    setUp(() {
      receita(2000);
      despesa(150);
      despesa(80, 'Lazer');
      receita(100, 'Presente');
    });

    test('por tipo', () {
      final receitas = gerenciador.filtrarPorTipo(TipoMovimentacao.receita);
      final despesas = gerenciador.filtrarPorTipo(TipoMovimentacao.despesa);
      expect(receitas.map((m) => m.id), [1, 4]);
      expect(despesas.map((m) => m.id), [2, 3]);
    });

    test('por categoria, sem diferenciar maiúsculas e acentos', () {
      expect(gerenciador.filtrarPorCategoria('lazer').single.id, 3);
      expect(gerenciador.filtrarPorCategoria('SALARIO').single.id, 1);
      expect(gerenciador.filtrarPorCategoria('Viagem'), isEmpty);
    });

    test('categorias usadas em ordem alfabética', () {
      expect(gerenciador.categoriasUsadas, [
        'Alimentação',
        'Lazer',
        'Presente',
        'Salário',
      ]);
    });
  });

  group('remoção', () {
    test('atualiza os totais', () {
      receita(1000);
      final mercado = despesa(300);
      despesa(50, 'Lazer');

      expect(gerenciador.remover(mercado.id), same(mercado));
      expect(gerenciador.totalDespesas, 50);
      expect(gerenciador.saldo, 950);
      expect(gerenciador.gastosPorCategoria(), {'Lazer': 50.0});
    });

    test('avisa quando o identificador não existe', () {
      receita(1000);
      expect(() => gerenciador.remover(99), throwsA(isA<ErroFinanceiro>()));
      expect(gerenciador.movimentacoes.length, 1);
    });

    test('não reaproveita identificadores', () {
      receita(10);
      final segunda = receita(20);
      gerenciador.remover(segunda.id);
      expect(receita(30).id, 3);
    });
  });

  group('edição', () {
    test('muda só o que foi informado e atualiza os totais', () {
      receita(1000);
      final original = despesa(300, 'Lazer', 'Cinema');
      despesa(50);

      final editada = gerenciador.editar(original.id, valor: 120);
      expect(editada.id, original.id);
      expect(editada.descricao, 'Cinema');
      expect(editada.categoria, 'Lazer');
      expect(editada.tipo, TipoMovimentacao.despesa);
      expect(gerenciador.saldo, 830);
      expect(gerenciador.movimentacoes.map((m) => m.id), [1, 2, 3]);

      gerenciador.editar(original.id, categoria: 'alimentacao');
      expect(gerenciador.gastosPorCategoria(), {'Alimentação': 170.0});
    });

    test('dados inválidos não alteram a movimentação', () {
      final original = despesa(300);
      final recusa = throwsA(isA<ErroFinanceiro>());
      expect(() => gerenciador.editar(1, descricao: ' '), recusa);
      expect(() => gerenciador.editar(1, valor: 0), recusa);
      expect(() => gerenciador.editar(1, categoria: ''), recusa);
      expect(() => gerenciador.editar(99, valor: 10), recusa);
      expect(gerenciador.movimentacoes.single, same(original));
    });
  });

  group('limites por categoria', () {
    test('calculam quanto os gastos passaram', () {
      expect(gerenciador.definirLimite('alimentacao', 100), 'Alimentação');
      despesa(99.9);
      expect(gerenciador.excessoDoLimite('Alimentação'), 0);
      despesa(0.1);
      expect(gerenciador.excessoDoLimite('Alimentação'), 0);
      despesa(25);
      expect(gerenciador.excessoDoLimite('Alimentação'), 25);
    });

    test('receitas não contam e categorias sem limite não avisam', () {
      gerenciador.definirLimite('Presente', 50);
      receita(500, 'Presente');
      despesa(1000, 'Moradia');
      expect(gerenciador.excessoDoLimite('Presente'), 0);
      expect(gerenciador.excessoDoLimite('Moradia'), 0);
    });

    test('podem ser trocados e removidos', () {
      gerenciador.definirLimite('Lazer', 50);
      gerenciador.definirLimite('LAZER', 80);
      expect(gerenciador.limites, {'Lazer': 80.0});
      gerenciador.removerLimite('Lazer');
      expect(gerenciador.limites, isEmpty);
    });

    test('recusam valor e categoria inválidos', () {
      final recusa = throwsA(isA<ErroFinanceiro>());
      expect(() => gerenciador.definirLimite('Lazer', 0), recusa);
      expect(() => gerenciador.definirLimite('  ', 50), recusa);
      expect(gerenciador.limites, isEmpty);
    });

    test('a despesa usa o nome da categoria do limite', () {
      gerenciador.definirLimite('Pets', 50);
      expect(despesa(60, 'pets').categoria, 'Pets');
      expect(gerenciador.excessoDoLimite('Pets'), 10);
    });
  });

  group('totais', () {
    test('começam zerados', () {
      expect(gerenciador.totalReceitas, 0);
      expect(gerenciador.totalDespesas, 0);
      expect(gerenciador.saldo, 0);
      expect(gerenciador.gastosPorCategoria(), isEmpty);
    });

    test('o saldo pode ficar negativo', () {
      receita(100);
      despesa(250.5);
      expect(gerenciador.saldo, -150.5);
    });

    test('somam centavos sem erro de arredondamento', () {
      receita(0.1);
      receita(0.2);
      despesa(0.3);
      expect(gerenciador.totalReceitas, 0.3);
      expect(gerenciador.saldo, 0);
    });

    test('gastos por categoria ignoram receitas e vêm do maior ao menor', () {
      receita(5000, 'Lazer');
      despesa(50, 'Lazer');
      despesa(700, 'Moradia');
      despesa(25, 'Lazer');
      final gastos = gerenciador.gastosPorCategoria();
      expect(gastos.keys, ['Moradia', 'Lazer']);
      expect(gastos['Lazer'], 75);
    });
  });

  group('resumo assíncrono', () {
    test('só entrega o resultado depois da espera', () async {
      receita(100);
      var terminou = false;
      final futuro = gerenciador
          .carregarResumo(espera: const Duration(milliseconds: 50))
          .whenComplete(() => terminou = true);

      expect(terminou, isFalse);
      await futuro;
      expect(terminou, isTrue);
    });

    test('traz os mesmos valores das movimentações', () async {
      receita(1000);
      despesa(400, 'Moradia');
      despesa(100, 'Lazer');

      final resumo = await gerenciador.carregarResumo(espera: Duration.zero);
      expect(resumo.totalReceitas, 1000);
      expect(resumo.totalDespesas, 500);
      expect(resumo.saldo, 500);
      expect(resumo.gastosPorCategoria, {'Moradia': 400.0, 'Lazer': 100.0});
    });
  });
}
