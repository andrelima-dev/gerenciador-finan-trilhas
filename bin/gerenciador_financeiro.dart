import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';

Future<void> main(List<String> arguments) async {
  final servico = GerenciadorFinanceiro();
  final app = AppConsole(servico);
  await app.executar();
}
