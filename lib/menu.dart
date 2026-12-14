import 'entrada.dart';
import 'formatacao.dart';
import 'gerenciador_financeiro.dart';
import 'movimentacao.dart';
import 'telas.dart';

/// Conversa com o usuário pelo terminal. As regras e os cálculos ficam no
/// [GerenciadorFinanceiro].
class Menu {
  final GerenciadorFinanceiro _gerenciador;

  Menu(this._gerenciador);

  /// Mostra o menu até o usuário escolher sair.
  Future<void> executar() async {
    mostrarBoasVindas();
    try {
      while (true) {
        mostrarMenu();
        final opcao = lerLinha('Escolha uma opção: ');
        if (opcao == '0') break;
        await _executarOpcao(opcao);
      }
    } on EntradaEncerrada {
      print('\n\nEntrada encerrada.');
    }
    print('\nAté a próxima! Cuide bem do seu cofrinho. 🐷');
  }

  Future<void> _executarOpcao(String opcao) async {
    try {
      switch (opcao) {
        case '1':
          _cadastrar(TipoMovimentacao.receita);
        case '2':
          _cadastrar(TipoMovimentacao.despesa);
        case '3':
          _listar();
        default:
          print('⚠️  Opção inválida. Escolha um dos números do menu.');
      }
    } on EntradaEncerrada {
      rethrow;
    } catch (erro) {
      // Nenhum erro de uma opção pode derrubar o programa: avisa e volta ao menu.
      print('⚠️  Não foi possível concluir: $erro');
    }
  }

  void _cadastrar(TipoMovimentacao tipo) {
    mostrarTitulo('NOVA ${tipo.nome.toUpperCase()}');
    final descricao = perguntar('Descrição: ', lerTexto);
    final valor = perguntar('Valor em reais (ex.: 1250,90): ', lerValor);

    final opcoes = _gerenciador.categoriasPara(tipo);
    print('Categorias:');
    mostrarOpcoes(opcoes);
    final categoria = perguntar(
      'Categoria (número ou outro nome): ',
      (resposta) => lerCategoria(resposta, opcoes),
    );

    final nova = _gerenciador.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
    print(
      '✅ ${tipo.nome} cadastrada com o ID ${nova.id}: ${nova.descricao}, '
      '${formatarReais(nova.valor)} em ${nova.categoria}.',
    );
  }

  void _listar() {
    mostrarTitulo('MOVIMENTAÇÕES');
    mostrarMovimentacoes(_gerenciador.movimentacoes);
  }
}
