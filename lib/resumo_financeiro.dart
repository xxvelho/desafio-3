/// Resultado dos cálculos mostrado na tela de resumo.
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;
  final Map<String, double> gastosPorCategoria;
  final Map<String, double> limites;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
    required this.limites,
  });
}
