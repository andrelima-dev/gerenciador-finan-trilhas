enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  const TipoMovimentacao(this.rotulo);

  final String rotulo; // nome que aparece na tela
}

class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;
  final DateTime data;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    DateTime? data,
  }) : data = data ?? DateTime.now() {
    // nao deixa criar uma movimentacao com dados errados
    if (descricao.trim().isEmpty) {
      throw ArgumentError('A descrição não pode ser vazia.');
    }
    if (categoria.trim().isEmpty) {
      throw ArgumentError('A categoria não pode ser vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor precisa ser um número positivo.');
    }
  }

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  @override
  String toString() {
    return '$id - ${tipo.rotulo} - $descricao - $categoria - $valor';
  }
}
