// Formata o valor em reais: 1234.5 -> R$ 1.234,50 (negativo fica -R$ 1.234,50)
String formatarReais(double valor) {
  int centavosTotal = (valor * 100).round();
  bool negativo = centavosTotal < 0;
  centavosTotal = centavosTotal.abs();

  String reais = (centavosTotal ~/ 100).toString();
  String centavos = (centavosTotal % 100).toString().padLeft(2, '0');

  // coloca o ponto de milhar
  String reaisComPonto = '';
  int contador = 0;
  for (int i = reais.length - 1; i >= 0; i--) {
    reaisComPonto = reais[i] + reaisComPonto;
    contador++;
    if (contador % 3 == 0 && i > 0) {
      reaisComPonto = '.$reaisComPonto';
    }
  }

  String sinal = negativo ? '-' : '';
  return '${sinal}R\$ $reaisComPonto,$centavos';
}

// Deixa a categoria padronizada: "  alimentação " -> "Alimentação"
String normalizarCategoria(String categoria) {
  String texto = categoria.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  if (texto.isEmpty) return texto;
  return texto[0].toUpperCase() + texto.substring(1);
}

// Corta textos grandes pra não quebrar a tabela
String cortarTexto(String texto, int tamanho) {
  if (texto.length <= tamanho) return texto;
  return '${texto.substring(0, tamanho - 3)}...';
}
