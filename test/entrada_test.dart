import 'dart:convert';

import 'package:desafio_3/desafio_3.dart';
import 'package:test/test.dart';

void main() {
  final recusa = throwsA(isA<ErroFinanceiro>());

  test('decodificarEntrada lê acentos em UTF-8 e em Latin-1', () {
    expect(decodificarEntrada(utf8.encode('Salário')), 'Salário');
    expect(decodificarEntrada(latin1.encode('Salário')), 'Salário');
  });

  test('lerTexto recusa textos vazios', () {
    expect(lerTexto('  Mercado '), 'Mercado');
    expect(() => lerTexto('   '), recusa);
  });

  test('lerInteiro respeita os limites', () {
    expect(lerInteiro(' 3 ', maximo: 5), 3);
    expect(lerInteiro('0'), 0);
    for (final resposta in ['', 'abc', '1.5', '-1', '6', '0x1', '9' * 30]) {
      expect(() => lerInteiro(resposta, maximo: 5), recusa, reason: resposta);
    }
  });

  test('lerCategoria aceita número da lista ou nome', () {
    const opcoes = ['Moradia', 'Lazer'];
    expect(lerCategoria('2', opcoes), 'Lazer');
    expect(lerCategoria(' Viagem ', opcoes), 'Viagem');
    for (final resposta in ['', '  ', '0', '3', '-1', '9' * 30]) {
      expect(() => lerCategoria(resposta, opcoes), recusa, reason: resposta);
    }
  });

  test('lerSimOuNao entende sim e não', () {
    expect(lerSimOuNao('S'), isTrue);
    expect(lerSimOuNao('sim'), isTrue);
    expect(lerSimOuNao('Não'), isFalse);
    expect(lerSimOuNao('n'), isFalse);
    expect(() => lerSimOuNao('talvez'), recusa);
    expect(() => lerSimOuNao(''), recusa);
  });
}
