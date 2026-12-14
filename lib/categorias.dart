import 'movimentacao.dart';

/// Categorias oferecidas no cadastro. O usuário também pode digitar a sua.
const Map<TipoMovimentacao, List<String>> categoriasSugeridas = {
  TipoMovimentacao.receita: ['Salário', 'Renda extra', 'Vendas', 'Presente'],
  TipoMovimentacao.despesa: [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Saúde',
    'Educação',
    'Lazer',
  ],
};

/// Texto usado para comparar categorias. Ignora acentos, maiúsculas e espaços
/// sobrando: "Alimentação" e " ALIMENTACAO " são a mesma categoria.
String chaveDaCategoria(String categoria) {
  const comAcento = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const semAcento = 'aaaaaeeeeiiiiooooouuuuc';

  var chave = categoria.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  for (var i = 0; i < comAcento.length; i++) {
    chave = chave.replaceAll(comAcento[i], semAcento[i]);
  }
  return chave;
}
