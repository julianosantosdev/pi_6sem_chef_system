import 'dart:async';
import 'dart:convert';

import 'package:chef_core/chef_core.dart';
import 'package:chef_cozinha/pedidos/pedidos_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('requisição congelada em segundo plano não vira erro nem trava a atualização', () async {
    final respostas = <Completer<http.Response>>[];
    final api = ChefApi(
      baseUrl: 'http://api',
      client: MockClient((_) {
        final c = Completer<http.Response>();
        respostas.add(c);
        return c.future;
      }),
    );
    final controller = PedidosController(api, intervalo: const Duration(hours: 1));

    controller.iniciar(); // 1ª requisição fica pendurada
    await pumpEventQueue();
    controller.pausar(); // app foi para segundo plano
    respostas[0].completeError(http.ClientException('timeout'));
    await pumpEventQueue();
    expect(controller.erro, isNull, reason: 'erro da requisição congelada é ignorado');

    controller.retomar(); // app voltou: nova requisição na hora
    await pumpEventQueue();
    expect(respostas, hasLength(2), reason: 'não ficou travado em _buscando');
    respostas[1].complete(http.Response(jsonEncode([]), 200));
    await pumpEventQueue();
    expect(controller.carregouUmaVez, isTrue);
    expect(controller.erro, isNull);

    controller.dispose();
  });

  test('conflito ao mudar status recarrega a lista com o estado real', () async {
    var status = 'ABERTO';
    final api = ChefApi(
      baseUrl: 'http://api',
      client: MockClient((req) async {
        if (req.method == 'PATCH') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'status': 409, 'error': 'Conflito', 'message': 'Transição não permitida.'})),
            409,
          );
        }
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'mesa': {'id': 1, 'numero': 1, 'quantidade': 4},
              'statusPedido': status,
              'criadoEm': '2026-11-28T20:00:00Z',
              'recebidoCozinhaEm': '2026-11-28T20:00:01Z',
              'itens': <Object>[],
              'total': 0,
            },
          ]),
          200,
        );
      }),
    );
    final controller = PedidosController(api, intervalo: const Duration(hours: 1));
    controller.iniciar();
    await pumpEventQueue();
    expect(controller.novos, hasLength(1));

    status = 'PREPARANDO'; // outro aparelho iniciou o preparo antes
    final erro = await controller.alterarStatus(controller.novos.single, StatusPedido.preparando);
    await pumpEventQueue();

    expect(erro, 'Transição não permitida.');
    expect(controller.novos, isEmpty);
    expect(controller.emPreparo, hasLength(1), reason: 'a recarga depois do 409 não foi descartada');

    controller.dispose();
  });
}
