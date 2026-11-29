import 'package:chef_core/chef_core.dart';
import 'package:chef_ui/chef_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../ambiente.dart';
import '../cardapio/cardapio_controller.dart';
import '../cardapio/cardapio_tela.dart';
import '../cardapio/carrinho.dart';
import '../pedidos/etapa_pedido.dart';
import '../pedidos/pedidos_mesa_controller.dart';
import '../pedidos/pedidos_mesa_tela.dart';
import 'escolher_mesa_tela.dart';
import 'modo_atendente.dart';

/// Tela principal da mesa: abas Cardápio e Meus pedidos.
class MesaHome extends StatefulWidget {
  const MesaHome({super.key, required this.ambiente, required this.mesa});

  final Ambiente ambiente;
  final Mesa mesa;

  @override
  State<MesaHome> createState() => _MesaHomeState();
}

class _MesaHomeState extends State<MesaHome> {
  final _carrinho = Carrinho();
  late final _cardapio = CardapioController(widget.ambiente.api, _carrinho)..carregar();
  late final _pedidos = PedidosMesaController(
    widget.ambiente.api,
    widget.mesa,
    intervalo: widget.ambiente.intervaloAtualizacao,
    aoMudarStatus: _avisarMudanca,
    ultimoPedidoEncerrado: widget.ambiente.config.ultimoPedidoEncerrado(widget.mesa.id),
  )..iniciar();

  int _aba = 0;

  /// Pausa a atualização automática enquanto o app está fora da tela.
  late final _ciclo = AppLifecycleListener(onHide: _pedidos.pausar, onShow: _pedidos.retomar);

  @override
  void initState() {
    super.initState();
    _ciclo; // cria o listener
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _pedidos.dispose();
    _cardapio.dispose();
    _carrinho.dispose();
    super.dispose();
  }

  void _avisarMudanca(Pedido pedido) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pedido #${pedido.id}: ${EtapaPedido.de(pedido).descricao}'),
        action: _aba == 1 ? null : SnackBarAction(label: 'Ver', onPressed: () => setState(() => _aba = 1)),
      ),
    );
  }

  void _pedidoEnviado(Pedido pedido) {
    _pedidos.adicionar(pedido);
    _cardapio.carregar(); // o estoque mudou
    setState(() => _aba = 1);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pedido #${pedido.id} enviado para a cozinha!')));
  }

  Future<void> _modoAtendente() async {
    final acao = await abrirModoAtendente(context, pin: widget.ambiente.pinAtendente, mesa: widget.mesa);
    switch (acao) {
      case AcaoAtendente.encerrarAtendimento:
        await _encerrarAtendimento();
      case AcaoAtendente.trocarMesa:
        await _trocarMesa();
      case null:
        break;
    }
  }

  Future<void> _encerrarAtendimento() async {
    await _pedidos.atualizar(); // garante que nenhum pedido recente fique de fora
    if (!mounted) return;
    final pendentes = _pedidos.emAndamento.length;
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Encerrar atendimento da mesa ${widget.mesa.numero}?'),
        content: Text(
          pendentes == 0
              ? 'Os pedidos deste atendimento deixam de aparecer neste aparelho. '
                    'Eles continuam registrados no sistema.'
              : 'Ainda há $pendentes pedido(s) em andamento na cozinha. '
                    'Eles continuam sendo preparados, mas deixam de aparecer aqui.',
        ),
        actions: [
          TextButton(
            style: ChefBotoes.neutro,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: pendentes == 0 ? null : ChefBotoes.perigoCheio,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Encerrar'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;

    final ultimo = _pedidos.ultimoPedidoId;
    await widget.ambiente.config.encerrarAtendimento(widget.mesa.id, ultimoPedidoId: ultimo);
    _pedidos.encerrarAtendimento(ultimo);
    _carrinho.limpar();
    if (!mounted) return;
    setState(() => _aba = 0);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Atendimento encerrado. Mesa pronta para os próximos clientes.')));
  }

  Future<void> _trocarMesa() async {
    await widget.ambiente.config.esquecerMesa();
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => EscolherMesaTela(ambiente: widget.ambiente)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // Segurar o logo/título abre o modo atendente (PIN).
        title: GestureDetector(onLongPress: _modoAtendente, child: TituloComLogo('Mesa ${widget.mesa.numero}')),
        flexibleSpace: const GradienteVinho(),
      ),
      body: IndexedStack(
        index: _aba,
        children: [
          CardapioTela(
            api: widget.ambiente.api,
            mesa: widget.mesa,
            cardapio: _cardapio,
            carrinho: _carrinho,
            onPedidoEnviado: _pedidoEnviado,
          ),
          PedidosMesaTela(controller: _pedidos),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _pedidos,
        builder: (context, _) {
          final ativos = _pedidos.emAndamento.length;
          return NavigationBar(
            selectedIndex: _aba,
            onDestinationSelected: (i) => setState(() => _aba = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Cardápio'),
              NavigationDestination(
                icon: Badge(isLabelVisible: ativos > 0, label: Text('$ativos'), child: const Icon(Icons.receipt_long)),
                label: 'Meus pedidos',
              ),
            ],
          );
        },
      ),
    );
  }
}
