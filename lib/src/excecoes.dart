// Erro quando o usuário digita algum dado inválido
class ValidacaoException implements Exception {
  final String mensagem;
  ValidacaoException(this.mensagem);

  @override
  String toString() => mensagem;
}

// Erro quando o ID digitado não existe
class MovimentacaoNaoEncontradaException implements Exception {
  final int id;
  MovimentacaoNaoEncontradaException(this.id);

  @override
  String toString() => 'Não existe movimentação com o ID $id.';
}

// Erro quando a entrada do teclado é fechada
class EntradaEncerradaException implements Exception {
  @override
  String toString() => 'Entrada encerrada.';
}
