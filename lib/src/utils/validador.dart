import '../excecoes.dart';

const double valorMaximo = 999999999.99;

// Transforma o texto digitado em valor.
// Aceita: 150 / 150.75 / 150,75 / 1.500,75
double converterValor(String? entrada) {
  String texto = (entrada ?? '')
      .trim()
      .replaceAll('R\$', '')
      .replaceAll(' ', '');

  if (texto.isEmpty) {
    throw ValidacaoException('O valor não pode ser vazio.');
  }

  if (texto.contains(',') && texto.contains('.')) {
    // formato 1.500,75
    texto = texto.replaceAll('.', '').replaceAll(',', '.');
  } else {
    texto = texto.replaceAll(',', '.');
  }

  if (texto.startsWith('-')) {
    throw ValidacaoException('O valor precisa ser maior que zero.');
  }

  // so aceita numeros (bloqueia letras, "NaN", "Infinity", 1e5...)
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(texto)) {
    throw ValidacaoException('Valor inválido. Digite só números (ex: 150,75).');
  }

  double? valor = double.tryParse(texto);
  if (valor == null || !valor.isFinite) {
    throw ValidacaoException('Valor inválido.');
  }

  // arredonda pra 2 casas
  valor = (valor * 100).round() / 100;

  if (valor <= 0) {
    throw ValidacaoException('O valor precisa ser maior que zero.');
  }
  if (valor > valorMaximo) {
    throw ValidacaoException('Valor muito alto.');
  }
  return valor;
}

// Não deixa descrição ou categoria vazia
String validarTexto(String? entrada, String campo, {int tamanhoMaximo = 40}) {
  String texto = (entrada ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  if (texto.isEmpty) {
    throw ValidacaoException('O campo $campo não pode ficar vazio.');
  }
  if (texto.length > tamanhoMaximo) {
    throw ValidacaoException(
      'O campo $campo pode ter no máximo $tamanhoMaximo caracteres.',
    );
  }
  return texto;
}

// Transforma o texto digitado em ID
int converterId(String? entrada) {
  int? id = int.tryParse((entrada ?? '').trim());
  if (id == null || id <= 0) {
    throw ValidacaoException('ID inválido. Digite um número inteiro.');
  }
  return id;
}
