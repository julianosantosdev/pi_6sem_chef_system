import 'package:chef_core/chef_core.dart';
import 'package:chef_ui/chef_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../carregando_ou_erro.dart';
import 'etapa_pedido.dart';
import 'pedidos_mesa_controller.dart';

class PedidosMesaTela extends StatelessWidget {
  const PedidosMesaTela({super.key, required this.controller});

  final PedidosMesaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.carregouUmaVez) {
          return CarregandoOuErro(erro: controller.erro, onTentar: controller.atualizar);
        }
        final pedidos = controller.pedidos;
        return RefreshIndicator(
          onRefresh: controller.atualizar,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (controller.erro != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Sem conexão com a API. Mostrando a última atualização.',
                    style: const TextStyle(color: ChefCores.perigo),
                  ),
                ),
              if (pedidos.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                    child: Text(
                      'Nenhum pedido ainda. Escolha algo no cardápio!',
                      style: TextStyle(color: ChefCores.textoSecundario),
                    ),
                  ),
                ),
              for (final p in pedidos) _PedidoCard(pedido: p),
            ],
          ),
        );
      },
    );
  }
}

class _PedidoCard extends StatelessWidget {
  const _PedidoCard({required this.pedido});

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final etapa = EtapaPedido.de(pedido);
    final criado = pedido.criadoEm;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Pedido #${pedido.id}',
                  style: textos.titleMedium?.copyWith(color: ChefCores.vinho, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                ChipStatus(status: pedido.status, texto: etapa.rotulo),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(etapa.descricao, style: textos.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                ),
                if (criado != null)
                  Text(
                    '${criado.hour.toString().padLeft(2, '0')}:${criado.minute.toString().padLeft(2, '0')}',
                    style: textos.bodySmall?.copyWith(color: ChefCores.textoSecundario),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (etapa == EtapaPedido.cancelado) _Cancelado() else _LinhaDoTempo(atual: etapa, cor: pedido.status.cor),
            const Divider(height: 24),
            for (final item in pedido.itens)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Text('${item.quantidade}× ', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item.nome)),
                    Text(
                      formatarCentavos(item.subtotalCentavos),
                      style: const TextStyle(color: ChefCores.textoSecundario),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Total', style: textos.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(
                  formatarCentavos(pedido.totalCentavos),
                  style: textos.titleMedium?.copyWith(color: ChefCores.dinheiro, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Enviado → Recebido → Em preparo → Pronto, na cor do status atual.
class _LinhaDoTempo extends StatelessWidget {
  const _LinhaDoTempo({required this.atual, required this.cor});

  final EtapaPedido atual;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final etapas = EtapaPedido.linhaDoTempo;
    final indiceAtual = etapas.indexOf(atual);
    Widget linha(bool ativa, {bool visivel = true}) =>
        Expanded(child: Container(height: 3, color: !visivel ? null : (ativa ? cor : ChefCores.borda)));

    // Cada etapa ocupa a mesma largura; o rótulo quebra linha se faltar espaço.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < etapas.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    linha(i <= indiceAtual, visivel: i > 0),
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: i <= indiceAtual ? cor : ChefCores.borda,
                      child: i < indiceAtual || (i == indiceAtual && atual == EtapaPedido.pronto)
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : i == indiceAtual
                          ? const CircleAvatar(radius: 4, backgroundColor: Colors.white)
                          : null,
                    ),
                    linha(i < indiceAtual, visivel: i < etapas.length - 1),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  etapas[i].rotulo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: i <= indiceAtual ? ChefCores.texto : ChefCores.textoSecundario,
                    fontWeight: i == indiceAtual ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Cancelado extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: ChefCores.perigo.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: const Row(
        children: [
          Icon(Icons.cancel, color: ChefCores.perigo),
          SizedBox(width: 8),
          Expanded(
            child: Text('Fale com um atendente se tiver dúvidas.', style: TextStyle(color: ChefCores.perigo)),
          ),
        ],
      ),
    );
  }
}
