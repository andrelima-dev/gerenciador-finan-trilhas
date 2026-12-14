import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  group('converterValor', () {
    test('aceita formatos com ponto, vírgula e milhar', () {
      expect(converterValor('150'), 150.0);
      expect(converterValor('150.75'), 150.75);
      expect(converterValor('150,75'), 150.75);
      expect(converterValor('1.500,50'), 1500.50);
      expect(converterValor('R\$ 89,90'), 89.90);
    });

    test('recusa valores vazios, negativos, zero e não numéricos', () {
      for (final entrada in [
        '',
        '   ',
        null,
        '-10',
        '0',
        '0,00',
        'abc',
        '12a',
      ]) {
        expect(
          () => converterValor(entrada),
          throwsA(isA<ValidacaoException>()),
          reason: 'entrada: $entrada',
        );
      }
    });

    test('recusa valores não finitos', () {
      for (final entrada in ['Infinity', 'NaN', '1e999', '1e5']) {
        expect(
          () => converterValor(entrada),
          throwsA(isA<ValidacaoException>()),
          reason: 'entrada: $entrada',
        );
      }
    });
  });

  group('formatarReais', () {
    test('usa padrão brasileiro com duas casas', () {
      expect(formatarReais(0), 'R\$ 0,00');
      expect(formatarReais(5.5), 'R\$ 5,50');
      expect(formatarReais(1234.567), 'R\$ 1.234,57');
      expect(formatarReais(1000000), 'R\$ 1.000.000,00');
    });

    test('mostra saldo negativo', () {
      expect(formatarReais(-250.4), '-R\$ 250,40');
    });
  });

  group('GerenciadorFinanceiro', () {
    late GerenciadorFinanceiro servico;

    setUp(() {
      servico = GerenciadorFinanceiro();
      servico.adicionar(
        descricao: 'Salário',
        valor: 3000,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      servico.adicionar(
        descricao: 'Mercado',
        valor: 500,
        tipo: TipoMovimentacao.despesa,
        categoria: 'alimentação',
      );
      servico.adicionar(
        descricao: 'Restaurante',
        valor: 120.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação ',
      );
      servico.adicionar(
        descricao: 'Aluguel',
        valor: 1200,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
      );
    });

    test('gera identificadores únicos e sequenciais', () {
      expect(servico.movimentacoes.map((m) => m.id), [1, 2, 3, 4]);
    });

    test('calcula totais e saldo', () {
      expect(servico.totalReceitas, 3000);
      expect(servico.totalDespesas, closeTo(1820.5, 0.001));
      expect(servico.saldo, closeTo(1179.5, 0.001));
    });

    test('agrupa gastos por categoria (ignorando maiúsculas e espaços)', () {
      final gastos = servico.gastosPorCategoria();
      expect(gastos.keys, ['Moradia', 'Alimentação']); // maior primeiro
      expect(gastos['Alimentação'], closeTo(620.5, 0.001));
      expect(gastos['Moradia'], 1200);
    });

    test('filtra por tipo e por categoria', () {
      expect(servico.filtrarPorTipo(TipoMovimentacao.receita), hasLength(1));
      expect(servico.filtrarPorTipo(TipoMovimentacao.despesa), hasLength(3));
      expect(servico.filtrarPorCategoria('ALIMENTAÇÃO'), hasLength(2));
      expect(servico.filtrarPorCategoria('Viagem'), isEmpty);
    });

    test('remover atualiza os totais e não reaproveita IDs', () {
      servico.remover(4);
      expect(servico.totalDespesas, closeTo(620.5, 0.001));
      expect(servico.gastosPorCategoria().containsKey('Moradia'), isFalse);

      final nova = servico.adicionar(
        descricao: 'Uber',
        valor: 30,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Transporte',
      );
      expect(nova.id, 5);
    });

    test('ID inexistente lança erro tratado', () {
      expect(
        () => servico.remover(99),
        throwsA(isA<MovimentacaoNaoEncontradaException>()),
      );
    });

    test('recusa descrição ou categoria vazias', () {
      expect(
        () => servico.adicionar(
          descricao: '  ',
          valor: 10,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Lazer',
        ),
        throwsA(isA<ValidacaoException>()),
      );
      expect(
        () => servico.adicionar(
          descricao: 'Cinema',
          valor: 10,
          tipo: TipoMovimentacao.despesa,
          categoria: '',
        ),
        throwsA(isA<ValidacaoException>()),
      );
    });

    test('saldo pode ficar negativo', () {
      servico.adicionar(
        descricao: 'Notebook',
        valor: 5000,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Outros',
      );
      expect(servico.saldo, lessThan(0));
    });

    test('carregarResumo é assíncrono e devolve os totais', () async {
      final resumo = await servico.carregarResumo(
        espera: const Duration(milliseconds: 10),
      );
      expect(resumo.totalReceitas, 3000);
      expect(resumo.saldo, closeTo(1179.5, 0.001));
      expect(resumo.quantidadeMovimentacoes, 4);
    });
  });
}
