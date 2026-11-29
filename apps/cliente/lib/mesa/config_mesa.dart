import 'package:shared_preferences/shared_preferences.dart';

/// Configuração deste aparelho, salva nele mesmo (sobrevive a reinícios do app).
///
/// Cada aparelho fica fixo numa mesa. O atendente escolhe a mesa uma vez e,
/// quando os clientes vão embora, encerra o atendimento: a partir daí o
/// aparelho só mostra pedidos feitos depois disso. Os pedidos antigos
/// continuam na API (para o backoffice); só deixam de aparecer aqui.
class ConfigMesa {
  ConfigMesa(this._prefs);

  static Future<ConfigMesa> carregar() async => ConfigMesa(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _chaveMesa = 'mesa_id';
  static String _chaveCorte(int mesaId) => 'mesa_${mesaId}_ultimo_pedido_encerrado';

  /// Mesa em que o aparelho está; `null` enquanto não foi configurado.
  int? get mesaId => _prefs.getInt(_chaveMesa);

  Future<void> definirMesa(int mesaId) => _prefs.setInt(_chaveMesa, mesaId);

  Future<void> esquecerMesa() => _prefs.remove(_chaveMesa);

  /// Pedidos com id até este valor são de atendimentos já encerrados.
  ///
  /// Usamos o id do pedido (sempre crescente na API) em vez de um horário
  /// para não depender de o relógio do aparelho bater com o do servidor.
  int ultimoPedidoEncerrado(int mesaId) => _prefs.getInt(_chaveCorte(mesaId)) ?? 0;

  Future<void> encerrarAtendimento(int mesaId, {required int ultimoPedidoId}) =>
      _prefs.setInt(_chaveCorte(mesaId), ultimoPedidoId);
}
