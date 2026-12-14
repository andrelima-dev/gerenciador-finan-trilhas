import 'dart:io';

// Cores no terminal (se o terminal nao suportar, mostra sem cor)
class Cores {
  static final bool ativo = stdout.hasTerminal && stdout.supportsAnsiEscapes;

  static String pintar(String codigo, String texto) {
    if (!ativo) return texto;
    return '\x1B[${codigo}m$texto\x1B[0m';
  }

  static String verde(String texto) => pintar('32', texto);
  static String vermelho(String texto) => pintar('31', texto);
  static String amarelo(String texto) => pintar('33', texto);
  static String ciano(String texto) => pintar('36', texto);
  static String negrito(String texto) => pintar('1', texto);
}
