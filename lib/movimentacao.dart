/// Erro de regra do sistema, com uma mensagem pronta para mostrar ao usuário.
class ErroFinanceiro implements Exception {
  final String mensagem;

  ErroFinanceiro(this.mensagem);

  @override
  String toString() => mensagem;
}

enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  final String nome;

  const TipoMovimentacao(this.nome);
}

/// Uma receita ou despesa registrada pelo usuário.
class Movimentacao {
  /// Maior valor aceito em uma movimentação.
  static const double valorMaximo = 999999999.99;

  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;

  Movimentacao({
    required this.id,
    required String descricao,
    required this.valor,
    required this.tipo,
    required String categoria,
  }) : descricao = descricao.trim(),
       categoria = categoria.trim() {
    if (this.descricao.isEmpty) {
      throw ErroFinanceiro('A descrição não pode ficar vazia.');
    }
    if (this.categoria.isEmpty) {
      throw ErroFinanceiro('A categoria não pode ficar vazia.');
    }
    validarValor(valor);
  }

  /// Valor em centavos. As somas usam centavos para não acumular os erros de
  /// arredondamento do double (0.1 + 0.2 não dá exatamente 0.3).
  int get centavos => (valor * 100).round();

  bool get ehReceita => tipo == TipoMovimentacao.receita;

  /// Lança [ErroFinanceiro] se o valor não for positivo e finito.
  static void validarValor(double valor) {
    if (!valor.isFinite) {
      throw ErroFinanceiro('O valor precisa ser um número finito.');
    }
    if (valor <= 0) {
      throw ErroFinanceiro('O valor precisa ser maior que zero.');
    }
    if (valor < 0.01) {
      throw ErroFinanceiro('O menor valor aceito é R\$ 0,01.');
    }
    if (valor > valorMaximo) {
      throw ErroFinanceiro('O maior valor aceito é R\$ 999.999.999,99.');
    }
  }
}
