import 'package:chef_core/chef_core.dart';
import 'package:chef_ui/chef_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('tema usa a paleta e a fonte do Cheff System', () {
    final tema = ChefTema.claro();
    expect(tema.brightness, Brightness.light);
    expect(tema.colorScheme.primary, ChefCores.vinho);
    expect(tema.colorScheme.error, ChefCores.perigo);
    expect(tema.scaffoldBackgroundColor, ChefCores.fundo);
    expect(tema.appBarTheme.backgroundColor, ChefCores.vinho);
    expect(tema.textTheme.bodyMedium?.fontFamily, ChefTema.fonte);
    expect(tema.filledButtonTheme.style?.backgroundColor?.resolve({}), ChefCores.sucesso);
  });

  test('cada status tem sua cor', () {
    expect(StatusPedido.aberto.cor, ChefCores.info);
    expect(StatusPedido.preparando.cor, ChefCores.aviso);
    expect(StatusPedido.concluido.cor, ChefCores.sucesso);
    expect(StatusPedido.cancelado.cor, ChefCores.perigo);
  });

  testWidgets('ChipStatus mostra o rótulo do status', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ChefTema.claro(),
        home: const Scaffold(body: ChipStatus(status: StatusPedido.preparando)),
      ),
    );
    expect(find.text('Em preparo'), findsOneWidget);
  });

  testWidgets('logo carrega os assets do pacote', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ChefTema.claro(),
        home: Scaffold(
          appBar: AppBar(title: const TituloComLogo('Cozinha')),
          body: const ChefLogo.vermelho(altura: 64),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cozinha'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.takeException(), isNull, reason: 'asset não encontrado gera exceção');
  });
}
