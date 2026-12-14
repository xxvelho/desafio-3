import 'formatacao.dart';
import 'movimentacao.dart';
import 'resumo_financeiro.dart';

const String nomeDoGerenciador = 'COFRINHO';

void mostrarBoasVindas() {
  print('');
  print('==========================================');
  print('             🐷  $nomeDoGerenciador  🐷');
  print('==========================================');
  print('Boas-vindas! Anote o que entra e o que sai');
  print('e descubra para onde vai o seu dinheiro.');
}

void mostrarMenu() {
  print('');
  print('--------------- MENU ---------------------');
  print('  1 - 💰 Cadastrar receita');
  print('  2 - 💸 Cadastrar despesa');
  print('  3 - 📋 Listar movimentações');
  print('  4 - 🔎 Filtrar movimentações');
  print('  5 - 📝 Editar movimentação');
  print('  6 - ❌ Remover movimentação');
  print('  7 - 📊 Ver resumo financeiro');
  print('  0 - 👋 Sair');
  print('------------------------------------------');
}

void mostrarTitulo(String titulo) {
  print('');
  print('>> $titulo');
}

/// Mostra uma lista numerada de opções, começando em 1.
void mostrarOpcoes(List<String> opcoes) {
  for (var i = 0; i < opcoes.length; i++) {
    print('  ${i + 1} - ${opcoes[i]}');
  }
}

/// Mostra as movimentações em uma tabela. Despesas aparecem com sinal negativo.
void mostrarMovimentacoes(List<Movimentacao> movimentacoes) {
  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação encontrada.');
    return;
  }

  print(_linha('ID', 'TIPO', 'DESCRIÇÃO', 'CATEGORIA', 'VALOR'));
  print('-' * 78);
  for (final m in movimentacoes) {
    final valor = formatarReais(m.ehReceita ? m.valor : -m.valor);
    print(_linha('${m.id}', m.tipo.nome, m.descricao, m.categoria, valor));
  }
  print('-' * 78);
  print('Registros: ${movimentacoes.length}');
}

void mostrarResumo(ResumoFinanceiro resumo) {
  mostrarTitulo('RESUMO FINANCEIRO');
  print(_total('Receitas', resumo.totalReceitas));
  print(_total('Despesas', resumo.totalDespesas));
  print(_total('Saldo', resumo.saldo));
  if (resumo.saldo < 0) {
    print('🔴 Saldo negativo: você gastou mais do que recebeu.');
  } else if (resumo.saldo > 0) {
    print('🟢 Saldo positivo: o cofrinho está engordando!');
  }

  mostrarTitulo('GASTOS POR CATEGORIA');
  if (resumo.gastosPorCategoria.isEmpty) {
    print('Nenhuma despesa cadastrada.');
    return;
  }
  resumo.gastosPorCategoria.forEach((categoria, gasto) {
    print(_total(categoria, gasto));
  });
}

/// Nome à esquerda e valor alinhado à direita.
String _total(String nome, double valor) =>
    '  ${ajustar(nome, 18)}${formatarReais(valor).padLeft(22)}';

String _linha(
  String id,
  String tipo,
  String descricao,
  String categoria,
  String valor,
) => [
  id.padLeft(4),
  ajustar(tipo, 7),
  ajustar(descricao, 25),
  ajustar(categoria, 16),
  valor.padLeft(18),
].join('  ');

/// Deixa o texto com exatamente [largura] caracteres, cortando com "…" ou
/// completando com espaços.
String ajustar(String texto, int largura) {
  // runes conta um emoji simples como um caractere e evita cortá-lo ao meio.
  final caracteres = texto.runes.toList();
  if (caracteres.length > largura) {
    return '${String.fromCharCodes(caracteres.take(largura - 1))}…';
  }
  return texto + ' ' * (largura - caracteres.length);
}
