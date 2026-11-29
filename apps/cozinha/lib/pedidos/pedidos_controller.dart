import 'dart:async';

import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

/// Estado da tela de pedidos da cozinha.
///
/// A lista é recarregada a cada [intervalo] por uma [ConsultaPeriodica].
/// Os pedidos chegam à cozinha pelo RabbitMQ dentro da API, e só aparecem
/// aqui depois disso.
class PedidosController extends ChangeNotifier {
  PedidosController(this._api, {this.intervalo = const Duration(seconds: 5), this.aoChegarPedidos});

  final ChefApi _api;
  final Duration intervalo;

  /// Chamado com os pedidos que apareceram desde a última atualização.
  final void Function(List<Pedido> novos)? aoChegarPedidos;

  late final _consulta = ConsultaPeriodica<List<Pedido>>(
    buscar: _api.listarPedidosCozinha,
    intervalo: intervalo,
    aoReceber: _receber,
    aoFalhar: _falhar,
  );

  List<Pedido> _pedidos = const [];
  bool _carregouUmaVez = false;
  String? _erro;
  DateTime? _atualizadoEm;
  final Set<int> _alterando = {};
  bool _descartado = false;

  bool get carregouUmaVez => _carregouUmaVez;
  String? get erro => _erro;
  DateTime? get atualizadoEm => _atualizadoEm;
  bool alterando(int pedidoId) => _alterando.contains(pedidoId);

  /// Fila da cozinha: o mais antigo primeiro.
  List<Pedido> get novos => _filtrar({StatusPedido.aberto}, maisAntigoPrimeiro: true);
  List<Pedido> get emPreparo => _filtrar({StatusPedido.preparando}, maisAntigoPrimeiro: true);

  /// Histórico: o mais recente primeiro.
  List<Pedido> get finalizados => _filtrar({StatusPedido.concluido, StatusPedido.cancelado}, maisAntigoPrimeiro: false);

  List<Pedido> _filtrar(Set<StatusPedido> status, {required bool maisAntigoPrimeiro}) {
    final lista = _pedidos.where((p) => status.contains(p.status)).toList();
    lista.sort((a, b) => maisAntigoPrimeiro ? a.id.compareTo(b.id) : b.id.compareTo(a.id));
    return lista;
  }

  void iniciar() => _consulta.iniciar();
  void pausar() => _consulta.pausar();
  void retomar() => _consulta.retomar();
  Future<void> atualizar() => _consulta.executar();

  void _receber(List<Pedido> lista) {
    if (_carregouUmaVez) {
      final idsAnteriores = {for (final p in _pedidos) p.id};
      final chegaram = lista.where((p) => !idsAnteriores.contains(p.id)).toList();
      if (chegaram.isNotEmpty) aoChegarPedidos?.call(chegaram);
    }
    _pedidos = lista;
    _erro = null;
    _carregouUmaVez = true;
    _atualizadoEm = DateTime.now();
    notifyListeners();
  }

  void _falhar(ApiException e) {
    _erro = e.mensagem;
    notifyListeners();
  }

  /// Retorna `null` em caso de sucesso, ou a mensagem de erro para exibir.
  Future<String?> alterarStatus(Pedido pedido, StatusPedido destino) async {
    if (!_alterando.add(pedido.id)) return null;
    // Uma atualização que saiu antes da mudança traria o status antigo de volta.
    _consulta.descartarEmAndamento();
    notifyListeners();
    String? erro;
    var recarregar = false;
    try {
      final atualizado = await _api.alterarStatus(pedido.id, destino);
      _pedidos = [for (final p in _pedidos) p.id == atualizado.id ? atualizado : p];
    } on ApiException catch (e) {
      erro = e.mensagem;
      // Se outro aparelho já mudou o pedido, a lista recarregada mostra o estado real.
      recarregar = e.conflito || e.naoEncontrado;
    } finally {
      _alterando.remove(pedido.id);
      _consulta.descartarEmAndamento();
      if (!_descartado) notifyListeners();
    }
    // Só depois do descarte acima, senão a própria recarga seria descartada.
    if (recarregar && !_descartado) unawaited(atualizar());
    return erro;
  }

  @override
  void dispose() {
    _descartado = true;
    _consulta.encerrar();
    super.dispose();
  }
}
