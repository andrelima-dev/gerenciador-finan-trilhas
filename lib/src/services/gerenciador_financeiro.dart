import '../excecoes.dart';
import '../models/movimentacao.dart';
import '../utils/formatador.dart';
import '../utils/validador.dart';

// Guarda os totais calculados para mostrar no resumo
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final Map<String, double> gastosPorCategoria;
  final int quantidadeMovimentacoes;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
    required this.quantidadeMovimentacoes,
  });

  double get saldo => totalReceitas - totalDespesas;
}

// Regras financeiras do sistema (cadastro, filtros, remoção e cálculos).
// Os dados ficam só na memória enquanto o programa está aberto.
class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get estaVazio => _movimentacoes.isEmpty;

  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    String descricaoOk = validarTexto(descricao, 'descrição');
    String categoriaOk = normalizarCategoria(
      validarTexto(categoria, 'categoria', tamanhoMaximo: 25),
    );

    if (!valor.isFinite || valor <= 0) {
      throw ValidacaoException('O valor precisa ser um número positivo.');
    }

    Movimentacao nova = Movimentacao(
      id: _proximoId,
      descricao: descricaoOk,
      valor: valor,
      tipo: tipo,
      categoria: categoriaOk,
    );
    _proximoId++; // o id nunca se repete, mesmo depois de remover
    _movimentacoes.add(nova);
    return nova;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((m) => m.tipo == tipo).toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    String procurada = normalizarCategoria(categoria);
    return _movimentacoes.where((m) => m.categoria == procurada).toList();
  }

  List<String> categoriasUtilizadas() {
    List<String> categorias = _movimentacoes
        .map((m) => m.categoria)
        .toSet()
        .toList();
    categorias.sort();
    return categorias;
  }

  Movimentacao buscarPorId(int id) {
    for (Movimentacao m in _movimentacoes) {
      if (m.id == id) return m;
    }
    throw MovimentacaoNaoEncontradaException(id);
  }

  Movimentacao remover(int id) {
    Movimentacao item = buscarPorId(id);
    _movimentacoes.remove(item);
    return item;
  }

  double get totalReceitas => _somarPorTipo(TipoMovimentacao.receita);

  double get totalDespesas => _somarPorTipo(TipoMovimentacao.despesa);

  double get saldo => totalReceitas - totalDespesas;

  double _somarPorTipo(TipoMovimentacao tipo) {
    double total = 0;
    for (Movimentacao m in _movimentacoes) {
      if (m.tipo == tipo) total += m.valor;
    }
    return total;
  }

  // soma as despesas de cada categoria (maior gasto aparece primeiro)
  Map<String, double> gastosPorCategoria() {
    Map<String, double> gastos = {};
    for (Movimentacao m in filtrarPorTipo(TipoMovimentacao.despesa)) {
      gastos[m.categoria] = (gastos[m.categoria] ?? 0) + m.valor;
    }

    var ordenado = gastos.entries.toList();
    ordenado.sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(ordenado);
  }

  // simula uma demora pra carregar o resumo (como se buscasse de um servidor)
  Future<ResumoFinanceiro> carregarResumo({
    Duration espera = const Duration(seconds: 2),
  }) async {
    await Future.delayed(espera);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: gastosPorCategoria(),
      quantidadeMovimentacoes: _movimentacoes.length,
    );
  }

  // dados ficticios pra testar mais rapido
  int carregarDadosDeExemplo() {
    var receita = TipoMovimentacao.receita;
    var despesa = TipoMovimentacao.despesa;
    int antes = _movimentacoes.length;

    adicionar(
      descricao: 'Salário de dezembro',
      valor: 4500,
      tipo: receita,
      categoria: 'Salário',
    );
    adicionar(
      descricao: 'Freela de site',
      valor: 1200,
      tipo: receita,
      categoria: 'Freelance',
    );
    adicionar(
      descricao: 'Aluguel do apartamento',
      valor: 1500,
      tipo: despesa,
      categoria: 'Moradia',
    );
    adicionar(
      descricao: 'Conta de luz',
      valor: 189.90,
      tipo: despesa,
      categoria: 'Moradia',
    );
    adicionar(
      descricao: 'Supermercado do mês',
      valor: 820.45,
      tipo: despesa,
      categoria: 'Alimentação',
    );
    adicionar(
      descricao: 'Pizza de sexta',
      valor: 79.90,
      tipo: despesa,
      categoria: 'Alimentação',
    );
    adicionar(
      descricao: 'Passe de ônibus',
      valor: 220,
      tipo: despesa,
      categoria: 'Transporte',
    );
    adicionar(
      descricao: 'Cinema com amigos',
      valor: 64,
      tipo: despesa,
      categoria: 'Lazer',
    );

    return _movimentacoes.length - antes;
  }
}
