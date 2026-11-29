import 'dart:async';

import 'package:chef_core/chef_core.dart';
import 'package:test/test.dart';

void main() {
  late List<Completer<int>> chamadas;
  late List<int> recebidos;
  late List<ApiException> erros;
  late ConsultaPeriodica<int> consulta;

  setUp(() {
    chamadas = [];
    recebidos = [];
    erros = [];
    consulta = ConsultaPeriodica<int>(
      buscar: () {
        final c = Completer<int>();
        chamadas.add(c);
        return c.future;
      },
      intervalo: const Duration(hours: 1),
      aoReceber: recebidos.add,
      aoFalhar: erros.add,
    );
  });

  tearDown(() => consulta.encerrar());

  test('entrega o resultado e o erro da API', () async {
    consulta.iniciar();
    chamadas[0].complete(7);
    await pumpEventQueue();
    expect(recebidos, [7]);

    consulta.executar();
    chamadas[1].completeError(ApiException('API fora do ar'));
    await pumpEventQueue();
    expect(erros.single.mensagem, 'API fora do ar');
  });

  test('não começa uma consulta enquanto a anterior não voltou', () async {
    consulta.iniciar();
    consulta.executar();
    consulta.executar();
    expect(chamadas, hasLength(1));

    chamadas[0].complete(1);
    await pumpEventQueue();
    consulta.executar();
    expect(chamadas, hasLength(2));
  });

  test('pausar descarta a consulta congelada e retomar consulta de novo', () async {
    consulta.iniciar();
    consulta.pausar();
    expect(consulta.rodando, isFalse);
    chamadas[0].completeError(ApiException('timeout'));
    await pumpEventQueue();
    expect(erros, isEmpty, reason: 'erro da consulta congelada é ignorado');

    consulta.retomar();
    expect(consulta.rodando, isTrue);
    expect(chamadas, hasLength(2), reason: 'não ficou travada esperando a congelada');
    chamadas[1].complete(2);
    await pumpEventQueue();
    expect(recebidos, [2]);
  });

  test('descartarEmAndamento ignora a resposta que ficou velha', () async {
    consulta.executar();
    consulta.descartarEmAndamento();
    chamadas[0].complete(1);
    await pumpEventQueue();
    expect(recebidos, isEmpty);
  });

  test('depois de encerrar não entrega nada nem consulta de novo', () async {
    consulta.iniciar();
    consulta.encerrar();
    chamadas[0].complete(1);
    await pumpEventQueue();
    expect(recebidos, isEmpty);

    consulta.retomar();
    await consulta.executar();
    expect(chamadas, hasLength(1));
  });
}
