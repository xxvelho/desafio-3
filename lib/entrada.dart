import 'dart:convert';
import 'dart:io';

import 'movimentacao.dart';

/// Lançada quando a entrada do terminal acaba (Ctrl+D ou Ctrl+Z).
class EntradaEncerrada implements Exception {}

/// Transforma os bytes digitados em texto. Tenta UTF-8 primeiro; se o terminal
/// usar outra codificação (como o console do Windows), usa Latin-1 para não
/// travar com acentos.
String decodificarEntrada(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Mostra a pergunta e lê uma linha do terminal.
String lerLinha(String pergunta) {
  stdout.write(pergunta);
  final String? linha;
  try {
    // Latin-1 lê cada byte sem erro, assim recuperamos os bytes originais.
    linha = stdin.readLineSync(encoding: latin1);
  } on StdinException {
    throw EntradaEncerrada();
  }
  if (linha == null) throw EntradaEncerrada();
  return decodificarEntrada(latin1.encode(linha)).trim();
}

/// Repete a pergunta até o [converter] aceitar a resposta. A cada
/// [ErroFinanceiro], mostra a mensagem e pergunta de novo.
T perguntar<T>(String pergunta, T Function(String resposta) converter) {
  while (true) {
    try {
      return converter(lerLinha(pergunta));
    } on ErroFinanceiro catch (erro) {
      print('⚠️  ${erro.mensagem}');
    }
  }
}

/// Aceita qualquer texto que não seja vazio.
String lerTexto(String resposta) {
  final texto = resposta.trim();
  if (texto.isEmpty) {
    throw ErroFinanceiro('Este campo não pode ficar vazio.');
  }
  return texto;
}

/// Aceita um número inteiro de [minimo] a [maximo].
int lerInteiro(String resposta, {int minimo = 0, int? maximo}) {
  // radix 10 recusa formatos como 0x1F.
  final numero = int.tryParse(resposta.trim(), radix: 10);
  if (numero == null) {
    throw ErroFinanceiro('Digite um número inteiro.');
  }
  if (numero < minimo || (maximo != null && numero > maximo)) {
    throw ErroFinanceiro(
      maximo == null
          ? 'Digite um número a partir de $minimo.'
          : 'Digite um número de $minimo a $maximo.',
    );
  }
  return numero;
}

/// Aceita o número de uma das [opcoes] ou o nome de outra categoria.
String lerCategoria(String resposta, List<String> opcoes) {
  final texto = resposta.trim();
  if (texto.isEmpty) {
    throw ErroFinanceiro('A categoria não pode ficar vazia.');
  }
  if (!RegExp(r'^-?\d+$').hasMatch(texto)) return texto;
  return opcoes[lerInteiro(texto, minimo: 1, maximo: opcoes.length) - 1];
}

/// Entende "s", "sim", "n" e "não".
bool lerSimOuNao(String resposta) => switch (resposta.trim().toLowerCase()) {
  's' || 'sim' => true,
  'n' || 'não' || 'nao' => false,
  _ => throw ErroFinanceiro('Responda com S ou N.'),
};
