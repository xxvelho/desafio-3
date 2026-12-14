import 'movimentacao.dart';

// "1.234" ou "1.234,56": pontos separando os milhares.
final _comMilhares = RegExp(r'^-?[1-9]\d{0,2}(\.\d{3})+(,\d{1,2})?$');

// "1234", "1234,56" ou "1234.56": até duas casas decimais.
final _simples = RegExp(r'^-?\d+([.,]\d{1,2})?$');

/// Converte o texto digitado em um valor em reais.
///
/// Aceita o jeito brasileiro de escrever ("1.250,90", "R$ 50") e também o
/// ponto decimal ("1250.90"). Lança [ErroFinanceiro] se o texto não for um
/// número ou se o valor não for positivo e finito.
double lerValor(String entrada) {
  var texto = entrada.trim().toUpperCase();
  if (texto.startsWith(r'R$')) {
    texto = texto.substring(2).trim();
  }

  if (_comMilhares.hasMatch(texto)) {
    texto = texto.replaceAll('.', '').replaceAll(',', '.');
  } else if (_simples.hasMatch(texto)) {
    texto = texto.replaceAll(',', '.');
  } else {
    throw ErroFinanceiro(
      'Valor inválido. Digite um número como 1250 ou 1250,90.',
    );
  }

  final valor = double.parse(texto);
  Movimentacao.validarValor(valor);
  return valor;
}

/// Mostra o valor em reais com duas casas decimais: -1234.5 → "-R$ 1.234,50".
String formatarReais(double valor) {
  final centavos = (valor * 100).round();
  final partes = (centavos.abs() / 100).toStringAsFixed(2).split('.');

  // Coloca um ponto a cada três dígitos, contando da direita.
  final inteiro = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );

  final sinal = centavos < 0 ? '-' : '';
  return '${sinal}R\$ $inteiro,${partes[1]}';
}
