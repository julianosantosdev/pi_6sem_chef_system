import 'dart:convert';

import 'package:chef_core/chef_core.dart';
import 'package:chef_cliente/ambiente.dart';
import 'package:chef_cliente/app.dart';
import 'package:chef_cliente/mesa/config_mesa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API falsa em memória com o mesmo formato da API real.
class ApiFalsa {
  final produtos = <Map<String, dynamic>>[
    {'id': 1, 'nome': 'Suco de laranja', 'precoVenda': 12.00, 'quantidade': 30, 'categoria': 'BEBIDA'},
    {'id': 2, 'nome': 'Porcao de batata', 'precoVenda': 25.00, 'quantidade': 20, 'categoria': 'ENTRADA'},
    {'id': 4, 'nome': 'Pudim', 'precoVenda': 10.00, 'quantidade': 1, 'categoria': 'SOBREMESA'},
  ];
  final pedidos = <Map<String, dynamic>>[];
  final corposPost = <Object?>[];
  String? erroNoPost;

  void mudarStatus(int id, String status) => pedidos.firstWhere((p) => p['id'] == id)['statusPedido'] = status;

  late final client = MockClient((req) async {
    http.Response json(Object corpo, [int status = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(corpo)), status, headers: {'content-type': 'application/json'});

    switch ((req.method, req.url.path)) {
      case ('GET', '/mesas'):
        return json([
          for (var n = 1; n <= 4; n++) {'id': n, 'numero': n, 'quantidade': 4},
        ]);
      case ('GET', '/produtos'):
        return json(produtos);
      case ('GET', '/pedidos'):
        final mesaId = int.parse(req.url.queryParameters['mesaId']!);
        return json(pedidos.where((p) => p['mesa']['id'] == mesaId).toList().reversed.toList());
      case ('POST', '/pedidos'):
        final corpo = jsonDecode(req.body) as Map<String, dynamic>;
        corposPost.add(corpo);
        if (erroNoPost != null) {
          return json({'status': 409, 'error': 'Conflito', 'message': erroNoPost}, 409);
        }
        final mesaId = corpo['mesaId'] as int;
        final itens = [
          for (final i in corpo['itens'] as List)
            () {
              final prod = produtos.firstWhere((p) => p['id'] == i['produtoId']);
              final qtd = i['quantidade'] as int;
              return {
                'produtoId': prod['id'],
                'nome': prod['nome'],
                'quantidade': qtd,
                'precoUnitario': prod['precoVenda'],
                'subtotal': (prod['precoVenda'] as double) * qtd,
              };
            }(),
        ];
        final pedido = {
          'id': pedidos.length + 1,
          'mesa': {'id': mesaId, 'numero': mesaId, 'quantidade': 4},
          'statusPedido': 'ABERTO',
          'criadoEm': DateTime.now().toUtc().toIso8601String(),
          'recebidoCozinhaEm': null,
          'itens': itens,
          'total': itens.fold<double>(0, (s, i) => s + (i['subtotal'] as double)),
        };
        pedidos.add(pedido);
        return json(pedido, 201);
    }
    return http.Response('', 404);
  });
}

const pin = '1234';

/// Abre o app. Sem mesa salva no aparelho, toca na [mesa] para configurá-lo.
/// [prefs] simula o que já estava salvo no aparelho.
Future<ApiFalsa> abrirMesa(WidgetTester tester, {int mesa = 2, ApiFalsa? api, Map<String, Object>? prefs}) async {
  telaDeCelular(tester);
  api ??= ApiFalsa();
  if (prefs != null) SharedPreferences.setMockInitialValues(prefs);
  final config = await ConfigMesa.carregar();
  await tester.pumpWidget(
    ClienteApp(
      ambiente: Ambiente(
        api: ChefApi(baseUrl: 'http://api', client: api.client),
        config: config,
        pinAtendente: pin,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (config.mesaId == null) {
    await tester.tap(find.text('$mesa'));
    await tester.pumpAndSettle();
  }
  return api;
}

/// Pedido já existente na API (de um atendimento anterior).
void pedidoNaApi(ApiFalsa api, {required int id, required int mesa, String status = 'CONCLUIDO'}) {
  api.pedidos.add({
    'id': id,
    'mesa': {'id': mesa, 'numero': mesa, 'quantidade': 4},
    'statusPedido': status,
    'criadoEm': DateTime.now().toUtc().toIso8601String(),
    'recebidoCozinhaEm': DateTime.now().toUtc().toIso8601String(),
    'itens': [
      {'produtoId': 1, 'nome': 'Suco de laranja', 'quantidade': 1, 'precoUnitario': 12.0, 'subtotal': 12.0},
    ],
    'total': 12.0,
  });
}

/// Segura o título, digita o PIN e escolhe a ação do modo atendente.
Future<void> modoAtendente(WidgetTester tester, String acao, {String pinDigitado = pin}) async {
  await tester.longPress(find.textContaining('Mesa ').first);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), pinDigitado);
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
  if (pinDigitado == pin) {
    await tester.tap(find.text(acao));
    await tester.pumpAndSettle();
  }
}

/// Celular pequeno: os testes falham se algum layout estourar a tela.
void telaDeCelular(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> fecharApp(WidgetTester tester) => tester.pumpWidget(const SizedBox());

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('escolhe a mesa, monta o pedido e envia para a cozinha', (tester) async {
    final api = await abrirMesa(tester);

    expect(find.text('Mesa 2'), findsOneWidget);
    expect(find.text('Entradas'), findsOneWidget);
    expect(find.text('Bebidas'), findsOneWidget);

    await tester.tap(find.byTooltip('Adicionar Porcao de batata'));
    await tester.pump();
    await tester.tap(find.byTooltip('Adicionar Suco de laranja'));
    await tester.pump();
    await tester.tap(find.byTooltip('Adicionar Suco de laranja'));
    await tester.pump();
    expect(find.text('Ver pedido (3)'), findsOneWidget);
    expect(find.text(r'R$ 49,00'), findsOneWidget);

    await tester.tap(find.text('Ver pedido (3)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar para a cozinha'));
    await tester.pumpAndSettle();

    expect(api.corposPost.single, {
      'mesaId': 2,
      'itens': [
        {'produtoId': 2, 'quantidade': 1},
        {'produtoId': 1, 'quantidade': 2},
      ],
    });
    expect(find.text('Pedido #1'), findsOneWidget, reason: 'foi para a aba Meus pedidos');
    expect(find.text('Enviando para a cozinha…'), findsOneWidget);

    await fecharApp(tester);
  });

  testWidgets('acompanha o status atualizado pela cozinha', (tester) async {
    final api = await abrirMesa(tester);
    await tester.tap(find.byTooltip('Adicionar Pudim'));
    await tester.pump();
    await tester.tap(find.text('Ver pedido (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar para a cozinha'));
    await tester.pumpAndSettle();

    api.mudarStatus(1, 'PREPARANDO');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Seu pedido está sendo preparado'), findsOneWidget);
    expect(find.text('Pedido #1: Seu pedido está sendo preparado'), findsOneWidget, reason: 'aviso');

    api.mudarStatus(1, 'CONCLUIDO');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Seu pedido está pronto!'), findsOneWidget);

    await fecharApp(tester);
  });

  testWidgets('não deixa passar do estoque', (tester) async {
    await abrirMesa(tester);
    await tester.tap(find.byTooltip('Adicionar Pudim')); // estoque = 1
    await tester.pump();
    final botao = tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip('Adicionar Pudim'), matching: find.byType(IconButton)),
    );
    expect(botao.onPressed, isNull);
    expect(find.text('Ver pedido (1)'), findsOneWidget);

    await fecharApp(tester);
  });

  testWidgets('mostra o erro da API ao enviar', (tester) async {
    final api = await abrirMesa(tester);
    api.erroNoPost = 'Estoque insuficiente para Porcao de batata.';
    await tester.tap(find.byTooltip('Adicionar Porcao de batata'));
    await tester.pump();
    await tester.tap(find.text('Ver pedido (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar para a cozinha'));
    await tester.pumpAndSettle();

    expect(find.text('Estoque insuficiente para Porcao de batata.'), findsOneWidget);
    expect(find.text('Enviar para a cozinha'), findsOneWidget, reason: 'continua na revisão do pedido');

    await fecharApp(tester);
  });

  group('aparelho fixo na mesa', () {
    testWidgets('lembra a mesa: reabre direto nela', (tester) async {
      await abrirMesa(tester, prefs: {'mesa_id': 3});
      expect(find.text('Mesa 3'), findsOneWidget);
      expect(find.text('Configurar aparelho'), findsNothing);
      await fecharApp(tester);
    });

    testWidgets('não há botão de trocar mesa à vista', (tester) async {
      await abrirMesa(tester);
      expect(find.text('Trocar mesa'), findsNothing);
      await fecharApp(tester);
    });

    testWidgets('PIN errado não abre o modo atendente', (tester) async {
      await abrirMesa(tester);
      await modoAtendente(tester, 'Encerrar atendimento', pinDigitado: '0000');
      expect(find.text('PIN incorreto'), findsOneWidget);
      expect(find.text('Encerrar atendimento'), findsNothing);
      await fecharApp(tester);
    });

    testWidgets('encerrar atendimento esconde os pedidos anteriores, mesmo após reiniciar', (tester) async {
      final api = ApiFalsa();
      pedidoNaApi(api, id: 1, mesa: 2);
      pedidoNaApi(api, id: 2, mesa: 2);
      await abrirMesa(tester, api: api);
      await tester.tap(find.text('Meus pedidos'));
      await tester.pumpAndSettle();
      expect(find.text('Pedido #2'), findsOneWidget);

      await modoAtendente(tester, 'Encerrar atendimento');
      await tester.tap(find.text('Encerrar'));
      await tester.pumpAndSettle();
      expect(find.text('Atendimento encerrado. Mesa pronta para os próximos clientes.'), findsOneWidget);

      await tester.tap(find.text('Meus pedidos'));
      await tester.pumpAndSettle();
      expect(find.text('Pedido #1'), findsNothing);
      expect(find.text('Pedido #2'), findsNothing);

      // Um pedido novo (do próximo cliente) aparece normalmente.
      pedidoNaApi(api, id: 3, mesa: 2, status: 'PREPARANDO');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Pedido #3'), findsOneWidget);

      // Reiniciar o app não traz o atendimento antigo de volta.
      await fecharApp(tester);
      await abrirMesa(tester, api: api);
      await tester.tap(find.text('Meus pedidos'));
      await tester.pumpAndSettle();
      expect(find.text('Pedido #3'), findsOneWidget);
      expect(find.text('Pedido #2'), findsNothing);
      await fecharApp(tester);
    });

    testWidgets('encerrar com pedido em andamento pede confirmação extra', (tester) async {
      final api = ApiFalsa();
      pedidoNaApi(api, id: 1, mesa: 2, status: 'PREPARANDO');
      await abrirMesa(tester, api: api);
      await modoAtendente(tester, 'Encerrar atendimento');
      expect(find.textContaining('Ainda há 1 pedido(s) em andamento'), findsOneWidget);
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meus pedidos'));
      await tester.pumpAndSettle();
      expect(find.text('Pedido #1'), findsOneWidget, reason: 'cancelou o encerramento');
      await fecharApp(tester);
    });

    testWidgets('trocar mesa volta para a configuração e esquece a mesa', (tester) async {
      await abrirMesa(tester, mesa: 2);
      await modoAtendente(tester, 'Trocar mesa');
      expect(find.text('Configurar aparelho'), findsOneWidget);
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();
      expect(find.text('Mesa 4'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getInt('mesa_id'), 4);
      await fecharApp(tester);
    });
  });
}
