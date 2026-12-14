import 'categorias.dart';
import 'movimentacao.dart';
import 'resumo_financeiro.dart';

/// Regras do sistema: guarda as movimentações em memória e faz os cálculos.
class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  final Map<String, double> _limites = {};
  int _proximoId = 1;

  /// Movimentações na ordem de cadastro. Quem recebe a lista não pode alterá-la.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  /// Registra uma receita ou despesa. Lança [ErroFinanceiro] se os dados
  /// forem inválidos.
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: _padronizarCategoria(categoria),
    );
    _movimentacoes.add(movimentacao);
    // Só avança depois da validação. Um id removido nunca é reaproveitado.
    _proximoId++;
    return movimentacao;
  }

  /// Procura pelo identificador. Lança [ErroFinanceiro] se ele não existir.
  Movimentacao buscar(int id) {
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.id == id) return movimentacao;
    }
    throw ErroFinanceiro('Não existe movimentação com o ID $id.');
  }

  /// Altera só os dados informados. O identificador e o tipo não mudam.
  Movimentacao editar(
    int id, {
    String? descricao,
    double? valor,
    String? categoria,
  }) {
    final atual = buscar(id);
    final editada = Movimentacao(
      id: atual.id,
      descricao: descricao ?? atual.descricao,
      valor: valor ?? atual.valor,
      tipo: atual.tipo,
      categoria: categoria == null
          ? atual.categoria
          : _padronizarCategoria(categoria),
    );
    _movimentacoes[_movimentacoes.indexOf(atual)] = editada;
    return editada;
  }

  /// Remove pelo identificador e devolve a movimentação removida.
  Movimentacao remover(int id) {
    final movimentacao = buscar(id);
    _movimentacoes.remove(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final chave = chaveDaCategoria(categoria);
    return _movimentacoes
        .where((m) => chaveDaCategoria(m.categoria) == chave)
        .toList();
  }

  /// Categorias com pelo menos uma movimentação, em ordem alfabética.
  List<String> get categoriasUsadas {
    final categorias = {for (final m in _movimentacoes) m.categoria}.toList();
    categorias.sort(
      (a, b) => chaveDaCategoria(a).compareTo(chaveDaCategoria(b)),
    );
    return categorias;
  }

  /// Categorias oferecidas no cadastro: as sugeridas e as criadas pelo usuário.
  List<String> categoriasPara(TipoMovimentacao tipo) => {
    ...?categoriasSugeridas[tipo],
    for (final m in filtrarPorTipo(tipo)) m.categoria,
    if (tipo == TipoMovimentacao.despesa) ..._limites.keys,
  }.toList();

  /// Limites de gasto definidos pelo usuário, por categoria.
  Map<String, double> get limites => Map.unmodifiable(_limites);

  /// Define o máximo que o usuário quer gastar em uma categoria e devolve o
  /// nome padronizado dela. Um novo limite substitui o anterior.
  String definirLimite(String categoria, double valor) {
    final nome = _padronizarCategoria(categoria);
    if (nome.isEmpty) {
      throw ErroFinanceiro('A categoria não pode ficar vazia.');
    }
    Movimentacao.validarValor(valor);
    _limites[nome] = valor;
    return nome;
  }

  void removerLimite(String categoria) => _limites.remove(categoria);

  /// Quanto os gastos da categoria passaram do limite. Devolve 0 quando não
  /// passaram ou quando ela não tem limite.
  double excessoDoLimite(String categoria) {
    final limite = _limites[categoria];
    final gasto = gastosPorCategoria()[categoria] ?? 0;
    if (limite == null || gasto <= limite) return 0;
    return gasto - limite;
  }

  double get totalReceitas => _centavosDe(TipoMovimentacao.receita) / 100;

  double get totalDespesas => _centavosDe(TipoMovimentacao.despesa) / 100;

  /// Receitas menos despesas. Fica negativo quando os gastos são maiores.
  double get saldo =>
      (_centavosDe(TipoMovimentacao.receita) -
          _centavosDe(TipoMovimentacao.despesa)) /
      100;

  /// Total gasto em cada categoria, do maior para o menor.
  Map<String, double> gastosPorCategoria() {
    final centavos = <String, int>{};
    for (final despesa in filtrarPorTipo(TipoMovimentacao.despesa)) {
      centavos[despesa.categoria] =
          (centavos[despesa.categoria] ?? 0) + despesa.centavos;
    }

    final ordenados = centavos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final gasto in ordenados) gasto.key: gasto.value / 100};
  }

  /// Monta o resumo financeiro. A [espera] simula o tempo de uma consulta a um
  /// servidor ou banco de dados.
  Future<ResumoFinanceiro> carregarResumo({
    Duration espera = const Duration(seconds: 2),
  }) async {
    await Future.delayed(espera);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldo: saldo,
      gastosPorCategoria: gastosPorCategoria(),
      limites: limites,
    );
  }

  int _centavosDe(TipoMovimentacao tipo) {
    var total = 0;
    for (final movimentacao in filtrarPorTipo(tipo)) {
      total += movimentacao.centavos;
    }
    return total;
  }

  /// Usa sempre a mesma grafia para a mesma categoria, para os gastos de
  /// "lazer" e "Lazer" caírem no mesmo grupo.
  String _padronizarCategoria(String categoria) {
    final chave = chaveDaCategoria(categoria);
    if (chave.isEmpty) return '';

    final conhecidas = [
      ...categoriasUsadas,
      ..._limites.keys,
      for (final sugeridas in categoriasSugeridas.values) ...sugeridas,
    ];
    for (final conhecida in conhecidas) {
      if (chaveDaCategoria(conhecida) == chave) return conhecida;
    }

    final nome = categoria.trim().replaceAll(RegExp(r'\s+'), ' ');
    return nome[0].toUpperCase() + nome.substring(1);
  }
}
