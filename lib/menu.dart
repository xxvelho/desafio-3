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
        case '4':
          _filtrar();
        case '5':
          _editar();
        case '6':
          _remover();
        case '7':
          _gerenciarLimites();
        case '8':
          await _mostrarResumo();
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
    _avisarSePassouDoLimite(nova);
  }

  void _listar() {
    mostrarTitulo('MOVIMENTAÇÕES');
    mostrarMovimentacoes(_gerenciador.movimentacoes);
  }

  void _filtrar() {
    mostrarTitulo('FILTRAR MOVIMENTAÇÕES');
    if (_semMovimentacoes()) return;

    mostrarOpcoes(['Só receitas', 'Só despesas', 'Por categoria']);
    print('  0 - Voltar');
    final opcao = perguntar(
      'Escolha o filtro: ',
      (resposta) => lerInteiro(resposta, maximo: 3),
    );

    switch (opcao) {
      case 1:
        _filtrarPorTipo(TipoMovimentacao.receita);
      case 2:
        _filtrarPorTipo(TipoMovimentacao.despesa);
      case 3:
        _filtrarPorCategoria();
    }
  }

  void _filtrarPorTipo(TipoMovimentacao tipo) {
    mostrarTitulo('${tipo.nome.toUpperCase()}S');
    mostrarMovimentacoes(_gerenciador.filtrarPorTipo(tipo));
  }

  void _filtrarPorCategoria() {
    final opcoes = _gerenciador.categoriasUsadas;
    print('Categorias com movimentações:');
    mostrarOpcoes(opcoes);
    final categoria = perguntar(
      'Categoria (número ou nome): ',
      (resposta) => lerCategoria(resposta, opcoes),
    );

    mostrarTitulo('CATEGORIA: ${categoria.toUpperCase()}');
    mostrarMovimentacoes(_gerenciador.filtrarPorCategoria(categoria));
  }

  void _editar() {
    mostrarTitulo('EDITAR MOVIMENTAÇÃO');
    if (_semMovimentacoes()) return;

    final atual = _escolherMovimentacao('editar');
    if (atual == null) return;

    print('Aperte Enter para manter o que está entre colchetes.');
    final descricao = perguntar(
      'Descrição [${atual.descricao}]: ',
      _opcional(lerTexto),
    );
    final valor = perguntar(
      'Valor [${formatarReais(atual.valor)}]: ',
      _opcional(lerValor),
    );

    final opcoes = _gerenciador.categoriasPara(atual.tipo);
    print('Categorias:');
    mostrarOpcoes(opcoes);
    final categoria = perguntar(
      'Categoria [${atual.categoria}]: ',
      _opcional((resposta) => lerCategoria(resposta, opcoes)),
    );

    final editada = _gerenciador.editar(
      atual.id,
      descricao: descricao,
      valor: valor,
      categoria: categoria,
    );
    print(
      '✅ ${editada.tipo.nome} ${editada.id} atualizada: ${editada.descricao}, '
      '${formatarReais(editada.valor)} em ${editada.categoria}.',
    );
    _avisarSePassouDoLimite(editada);
  }

  /// Aceita também uma resposta vazia, que devolve null.
  T? Function(String) _opcional<T>(T Function(String) converter) =>
      (resposta) => resposta.isEmpty ? null : converter(resposta);

  void _remover() {
    mostrarTitulo('REMOVER MOVIMENTAÇÃO');
    if (_semMovimentacoes()) return;

    final escolhida = _escolherMovimentacao('remover');
    if (escolhida == null) return;

    final confirmou = perguntar(
      'Remover "${escolhida.descricao}" de ${formatarReais(escolhida.valor)}? '
      '(S/N) ',
      lerSimOuNao,
    );
    if (!confirmou) {
      print('Nada foi removido.');
      return;
    }

    _gerenciador.remover(escolhida.id);
    print(
      '✅ ${escolhida.tipo.nome} removida. '
      'Saldo atual: ${formatarReais(_gerenciador.saldo)}.',
    );
  }

  void _avisarSePassouDoLimite(Movimentacao movimentacao) {
    if (movimentacao.ehReceita) return;
    final excesso = _gerenciador.excessoDoLimite(movimentacao.categoria);
    if (excesso > 0) {
      print(
        '🚨 Atenção: ${movimentacao.categoria} passou do limite em '
        '${formatarReais(excesso)}.',
      );
    }
  }

  void _gerenciarLimites() {
    mostrarTitulo('LIMITES POR CATEGORIA');
    mostrarLimites(_gerenciador.limites, _gerenciador.gastosPorCategoria());

    print('');
    mostrarOpcoes(['Definir ou alterar um limite', 'Remover um limite']);
    print('  0 - Voltar');
    final opcao = perguntar(
      'Escolha uma opção: ',
      (resposta) => lerInteiro(resposta, maximo: 2),
    );

    switch (opcao) {
      case 1:
        _definirLimite();
      case 2:
        _removerLimite();
    }
  }

  void _definirLimite() {
    final opcoes = _gerenciador.categoriasPara(TipoMovimentacao.despesa);
    print('Categorias:');
    mostrarOpcoes(opcoes);
    final resposta = perguntar(
      'Categoria (número ou outro nome): ',
      (resposta) => lerCategoria(resposta, opcoes),
    );
    final valor = perguntar('Limite em reais (ex.: 500): ', lerValor);

    final categoria = _gerenciador.definirLimite(resposta, valor);
    print('✅ Limite de $categoria: ${formatarReais(valor)}.');

    final excesso = _gerenciador.excessoDoLimite(categoria);
    if (excesso > 0) {
      print('🚨 Os gastos atuais já passam em ${formatarReais(excesso)}.');
    }
  }

  void _removerLimite() {
    final categorias = _gerenciador.limites.keys.toList();
    if (categorias.isEmpty) {
      print('Não há limite para remover.');
      return;
    }
    mostrarOpcoes(categorias);
    final numero = perguntar(
      'Número do limite para remover (0 para voltar): ',
      (resposta) => lerInteiro(resposta, maximo: categorias.length),
    );
    if (numero == 0) return;

    final categoria = categorias[numero - 1];
    _gerenciador.removerLimite(categoria);
    print('✅ Limite de $categoria removido.');
  }

  Future<void> _mostrarResumo() async {
    print('\n⏳ Carregando o resumo financeiro...');
    final resumo = await _gerenciador.carregarResumo();
    mostrarResumo(resumo);
  }

  /// Avisa e devolve true quando ainda não há nada cadastrado.
  bool _semMovimentacoes() {
    if (_gerenciador.movimentacoes.isNotEmpty) return false;
    print('Ainda não há movimentações. Cadastre uma receita ou despesa antes.');
    return true;
  }

  /// Mostra a lista e pede um ID até o usuário digitar um que exista.
  /// Devolve null se ele preferir voltar.
  Movimentacao? _escolherMovimentacao(String acao) {
    mostrarMovimentacoes(_gerenciador.movimentacoes);
    return perguntar('ID para $acao (0 para voltar): ', (resposta) {
      final id = lerInteiro(resposta);
      return id == 0 ? null : _gerenciador.buscar(id);
    });
  }
}
