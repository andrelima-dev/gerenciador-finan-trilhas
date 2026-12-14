import 'dart:convert';
import 'dart:io';

import '../excecoes.dart';
import '../models/movimentacao.dart';
import '../services/gerenciador_financeiro.dart';
import '../utils/formatador.dart';
import '../utils/validador.dart';
import 'cores.dart';

const String nomeDoApp = 'Cofrinho Digital';

const List<String> categoriasDeReceita = [
  'Salário',
  'Freelance',
  'Investimentos',
  'Presente',
  'Outros',
];

const List<String> categoriasDeDespesa = [
  'Alimentação',
  'Moradia',
  'Transporte',
  'Saúde',
  'Educação',
  'Lazer',
  'Outros',
];

// Classe que cuida da parte visual (menu, perguntas e mensagens)
class AppConsole {
  final GerenciadorFinanceiro servico;
  final int maxTentativas = 3;
  final String linha = '=' * 74;
  final String linhaFina = '-' * 74;

  AppConsole(this.servico);

  Future<void> executar() async {
    mostrarBoasVindas();

    var rodando = true;
    while (rodando) {
      mostrarMenu();
      try {
        String opcao = ler('Escolha uma opção: ');
        rodando = await tratarOpcao(opcao);
      } on EntradaEncerradaException {
        // se a entrada for fechada (Ctrl+C / Ctrl+Z) sai do programa
        rodando = false;
        mostrarDespedida();
      } on ValidacaoException catch (e) {
        mostrarErro(e.mensagem);
      } on MovimentacaoNaoEncontradaException catch (e) {
        mostrarErro(e.toString());
      } catch (e) {
        // qualquer outro erro: mostra a mensagem e volta pro menu
        mostrarErro('Erro inesperado: $e');
      }
    }
  }

  // retorna false quando o usuário escolhe sair
  Future<bool> tratarOpcao(String opcao) async {
    switch (opcao) {
      case '1':
        cadastrar(TipoMovimentacao.receita);
      case '2':
        cadastrar(TipoMovimentacao.despesa);
      case '3':
        listarTodas();
      case '4':
        filtrar();
      case '5':
        remover();
      case '6':
        await mostrarResumo();
      case '7':
        carregarExemplos();
      case '0':
        mostrarDespedida();
        return false;
      default:
        mostrarErro('Opção "$opcao" inválida. Digite um número de 0 a 7.');
        return true;
    }
    pausar();
    return true;
  }

  void mostrarBoasVindas() {
    print('');
    print(Cores.ciano(linha));
    print(Cores.negrito(Cores.ciano('   $nomeDoApp - gerenciador financeiro')));
    print(Cores.ciano(linha));
    print('   Bem-vindo(a)! Aqui você registra suas receitas e despesas,');
    print('   acompanha o saldo e vê em quais categorias está gastando mais.');
    print(Cores.ciano(linha));
  }

  void mostrarMenu() {
    print('');
    print(Cores.negrito('  MENU'));
    print('  [1] Cadastrar receita');
    print('  [2] Cadastrar despesa');
    print('  [3] Listar movimentações');
    print('  [4] Filtrar movimentações');
    print('  [5] Remover movimentação');
    print('  [6] Resumo financeiro');
    print('  [7] Carregar dados de exemplo');
    print('  [0] Sair');
    print('');
  }

  void cadastrar(TipoMovimentacao tipo) {
    bool ehReceita = tipo == TipoMovimentacao.receita;
    titulo(ehReceita ? 'NOVA RECEITA' : 'NOVA DESPESA');

    String descricao = perguntarAteValido(
      'Descrição: ',
      (texto) => validarTexto(texto, 'descrição'),
    );
    double valor = perguntarAteValido('Valor (R\$): ', converterValor);

    List<String> sugestoes = ehReceita
        ? categoriasDeReceita
        : categoriasDeDespesa;
    print('');
    print('  Categorias (digite o número ou o nome de uma nova):');
    for (var i = 0; i < sugestoes.length; i++) {
      print('    ${i + 1} - ${sugestoes[i]}');
    }
    String categoria = perguntarAteValido(
      'Categoria: ',
      (texto) => escolherDaLista(texto, sugestoes),
    );

    Movimentacao nova = servico.adicionar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    mostrarSucesso(
      '${tipo.rotulo} cadastrada! ID ${nova.id} | ${nova.descricao} | '
      '${formatarReais(nova.valor)} | ${nova.categoria}',
    );
  }

  void listarTodas() {
    titulo('MOVIMENTAÇÕES');
    imprimirTabela(servico.movimentacoes);
  }

  void filtrar() {
    titulo('FILTRAR MOVIMENTAÇÕES');
    if (servico.estaVazio) {
      mostrarAviso('Nenhuma movimentação cadastrada ainda.');
      return;
    }

    print('  [1] Somente receitas');
    print('  [2] Somente despesas');
    print('  [3] Por categoria');
    print('  [0] Voltar');
    String opcao = ler('Filtrar por: ');

    if (opcao == '1') {
      print('\n  Receitas:');
      imprimirTabela(servico.filtrarPorTipo(TipoMovimentacao.receita));
    } else if (opcao == '2') {
      print('\n  Despesas:');
      imprimirTabela(servico.filtrarPorTipo(TipoMovimentacao.despesa));
    } else if (opcao == '3') {
      List<String> categorias = servico.categoriasUtilizadas();
      print('');
      for (var i = 0; i < categorias.length; i++) {
        print('    ${i + 1} - ${categorias[i]}');
      }
      String categoria = escolherDaLista(
        ler('Categoria (número ou nome): '),
        categorias,
      );
      print('\n  Categoria ${normalizarCategoria(categoria)}:');
      imprimirTabela(servico.filtrarPorCategoria(categoria));
    } else if (opcao != '0') {
      mostrarErro('Opção de filtro "$opcao" inválida.');
    }
  }

  void remover() {
    titulo('REMOVER MOVIMENTAÇÃO');
    if (servico.estaVazio) {
      mostrarAviso('Nenhuma movimentação cadastrada ainda.');
      return;
    }

    imprimirTabela(servico.movimentacoes);
    int id = converterId(ler('ID da movimentação que deseja remover: '));
    Movimentacao item = servico.buscarPorId(id); // da erro se nao existir

    String resposta = ler(
      'Confirma remover "${item.descricao}" (${formatarReais(item.valor)})? (s/n): ',
    ).toLowerCase();

    if (resposta != 's' && resposta != 'sim') {
      mostrarAviso('Remoção cancelada.');
      return;
    }

    servico.remover(id);
    mostrarSucesso('Movimentação $id removida. Valores atualizados:');
    print('    Receitas: ${Cores.verde(formatarReais(servico.totalReceitas))}');
    print(
      '    Despesas: ${Cores.vermelho(formatarReais(servico.totalDespesas))}',
    );
    print('    Saldo:    ${corDoSaldo(servico.saldo)}');
  }

  Future<void> mostrarResumo() async {
    titulo('RESUMO FINANCEIRO');

    // começa a carregar o resumo e vai mostrando pontinhos enquanto espera
    Future<ResumoFinanceiro> carregando = servico.carregarResumo();
    bool terminou = false;
    carregando.whenComplete(() => terminou = true);

    stdout.write(Cores.amarelo('  Carregando resumo'));
    while (!terminou) {
      await Future.delayed(Duration(milliseconds: 400));
      stdout.write(Cores.amarelo('.'));
    }
    ResumoFinanceiro resumo = await carregando;
    print(Cores.verde(' ok'));
    print('');

    print('  Movimentações registradas: ${resumo.quantidadeMovimentacoes}');
    print(
      '  Total de receitas:  ${Cores.verde(formatarReais(resumo.totalReceitas))}',
    );
    print(
      '  Total de despesas:  ${Cores.vermelho(formatarReais(resumo.totalDespesas))}',
    );
    print('  Saldo:              ${corDoSaldo(resumo.saldo)}');

    if (resumo.saldo < 0) {
      mostrarAviso('Cuidado: você gastou mais do que recebeu!');
    }

    print('\n  Gastos por categoria:');
    if (resumo.gastosPorCategoria.isEmpty) {
      mostrarAviso('Nenhuma despesa registrada.');
      return;
    }

    resumo.gastosPorCategoria.forEach((categoria, total) {
      double porcentagem = total / resumo.totalDespesas * 100;
      int tamanhoBarra = (porcentagem / 5).round();
      if (tamanhoBarra < 1) tamanhoBarra = 1;
      String barra = '#' * tamanhoBarra;
      String textoPorcentagem = porcentagem
          .toStringAsFixed(1)
          .replaceAll('.', ',');
      print(
        '  ${categoria.padRight(16)}'
        '${formatarReais(total).padLeft(16)}  '
        '${textoPorcentagem.padLeft(5)}%  '
        '${Cores.vermelho(barra)}',
      );
    });
  }

  void carregarExemplos() {
    titulo('DADOS DE EXEMPLO');
    int quantidade = servico.carregarDadosDeExemplo();
    mostrarSucesso('$quantidade movimentações de teste foram adicionadas.');
  }

  void mostrarDespedida() {
    print('');
    print(Cores.ciano(linha));
    print(Cores.ciano('   Obrigado por usar o $nomeDoApp. Até mais!'));
    print(Cores.ciano(linha));
  }

  void imprimirTabela(List<Movimentacao> lista) {
    if (lista.isEmpty) {
      mostrarAviso('Nenhuma movimentação encontrada.');
      return;
    }

    print(
      Cores.negrito(
        '  ${'ID'.padRight(5)}${'TIPO'.padRight(9)}'
        '${'DESCRIÇÃO'.padRight(28)}${'CATEGORIA'.padRight(16)}'
        '${'VALOR'.padLeft(17)}',
      ),
    );
    print('  $linhaFina');

    double saldoDaLista = 0;
    for (Movimentacao m in lista) {
      String sinal = m.ehReceita ? '+' : '-';
      String valor = '$sinal ${formatarReais(m.valor)}'.padLeft(17);
      print(
        '  ${m.id.toString().padRight(5)}'
        '${m.tipo.rotulo.padRight(9)}'
        '${cortarTexto(m.descricao, 26).padRight(28)}'
        '${cortarTexto(m.categoria, 15).padRight(16)}'
        '${m.ehReceita ? Cores.verde(valor) : Cores.vermelho(valor)}',
      );

      if (m.ehReceita) {
        saldoDaLista += m.valor;
      } else {
        saldoDaLista -= m.valor;
      }
    }

    print('  $linhaFina');
    String saldoTexto = formatarReais(saldoDaLista).padLeft(17);
    print(
      '  Total: ${lista.length} registro(s)'.padRight(60) +
          (saldoDaLista < 0
              ? Cores.vermelho(saldoTexto)
              : Cores.verde(saldoTexto)),
    );
  }

  // le o que o usuario digitou
  String ler(String mensagem) {
    stdout.write('  > $mensagem');
    String? entrada = stdin.readLineSync(encoding: utf8);
    if (entrada == null) throw EntradaEncerradaException();
    return entrada.trim();
  }

  // pergunta de novo enquanto a resposta for invalida (ate 3 vezes)
  T perguntarAteValido<T>(String mensagem, T Function(String) converter) {
    for (var tentativa = 1; tentativa <= maxTentativas; tentativa++) {
      try {
        return converter(ler(mensagem));
      } on ValidacaoException catch (e) {
        int restam = maxTentativas - tentativa;
        if (restam > 0) {
          mostrarErro('${e.mensagem} Tente de novo ($restam restante(s)).');
        } else {
          mostrarErro(e.mensagem);
        }
      }
    }
    throw ValidacaoException(
      'Cadastro cancelado: muitas tentativas inválidas.',
    );
  }

  // aceita o numero da categoria na lista ou o nome digitado
  String escolherDaLista(String entrada, List<String> opcoes) {
    int? numero = int.tryParse(entrada);
    if (numero != null) {
      if (numero >= 1 && numero <= opcoes.length) {
        return opcoes[numero - 1];
      }
      throw ValidacaoException('Escolha um número de 1 a ${opcoes.length}.');
    }
    return validarTexto(entrada, 'categoria', tamanhoMaximo: 25);
  }

  void pausar() {
    stdout.write('\n  Aperte ENTER para voltar ao menu...');
    if (stdin.readLineSync() == null) throw EntradaEncerradaException();
  }

  String corDoSaldo(double valor) {
    String texto = formatarReais(valor);
    return valor < 0 ? Cores.vermelho(texto) : Cores.verde(texto);
  }

  void titulo(String texto) {
    print('');
    print(Cores.ciano(linha));
    print(Cores.negrito(Cores.ciano('  $texto')));
    print(Cores.ciano(linha));
  }

  void mostrarSucesso(String texto) => print(Cores.verde('\n  $texto'));
  void mostrarAviso(String texto) => print(Cores.amarelo('  Aviso: $texto'));
  void mostrarErro(String texto) => print(Cores.vermelho('  Erro: $texto'));
}
