import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

import 'chef_cores.dart';

/// Cores de cada status de pedido, iguais nos dois apps.
extension StatusPedidoVisual on StatusPedido {
  Color get cor => switch (this) {
    StatusPedido.aberto => ChefCores.info,
    StatusPedido.preparando => ChefCores.aviso,
    StatusPedido.concluido => ChefCores.sucesso,
    StatusPedido.cancelado => ChefCores.perigo,
  };

  /// Fundo claro para chips e etiquetas.
  Color get corFundo => cor.withValues(alpha: 0.12);
}

/// Etiqueta arredondada com a cor do status.
class ChipStatus extends StatelessWidget {
  const ChipStatus({super.key, required this.status, this.texto});

  final StatusPedido status;

  /// Texto exibido; por padrão `status.rotulo`.
  final String? texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: status.corFundo, borderRadius: BorderRadius.circular(20)),
      child: Text(
        texto ?? status.rotulo,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: status.cor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
