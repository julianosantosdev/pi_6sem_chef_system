import 'package:material_ui/material_ui.dart';

import 'chef_cores.dart';

/// Estilos de botão além do padrão do tema (FilledButton verde).
abstract final class ChefBotoes {
  /// Ação destrutiva em texto (ex.: "Cancelar" pedido).
  static final perigo = TextButton.styleFrom(foregroundColor: ChefCores.perigo);

  /// Botão cheio vermelho (ex.: confirmar cancelamento).
  static final perigoCheio = FilledButton.styleFrom(backgroundColor: ChefCores.perigo, foregroundColor: Colors.white);

  /// Ação secundária em texto cinza (ex.: "Voltar").
  static final neutro = TextButton.styleFrom(foregroundColor: ChefCores.neutro);
}
