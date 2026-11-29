import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

/// Pedidos da mesa, recarregados a cada [intervalo] para acompanhar o preparo.
///
/// A cozinha muda o status pela API; o app acompanha consultando
/// `GET /pedidos?mesaId=` com uma [ConsultaPeriodica].
class PedidosMesaController extends ChangeNotifier {
  PedidosMesaController(
    this._api,
    this.mesa, {
    this.intervalo = const Duration(seconds: 5),
    this.aoMudarStatus,
    int ultimoPedidoEncerrado = 0,
  }) : _corte = ultimoPedidoEncerrado;

  final ChefApi _api;
  final Mesa mesa;
  final Duration intervalo;

  /// Chamado quando um pedido já conhecido muda de status.
  final void Function(Pedido pedido)? aoMudarStatus;

  late final _consulta = ConsultaPeriodica<List<Pedido>>(
    buscar: () => _api.listarPedidos(mesaId: mesa.id),
    intervalo: intervalo,
    aoReceber: _receber,
    aoFalhar: _falhar,
  );

  /// Todos os pedidos da mesa na API, inclusive de atendimentos anteriores.
  List<Pedido> _todos = const [];

  /// Pedidos com id até aqui são de atendimentos já encerrados e não aparecem.
  int _corte;
  bool _carregouUmaVez = false;
  String? _erro;

  /// Pedidos do atendimento atual, do mais recente para o mais antigo (ordem da API).
  List<Pedido> get pedidos => [
    for (final p in _todos)
      if (p.id > _corte) p,
  ];

  /// Maior id de pedido já visto para a mesa (marca o fim do atendimento ao encerrar).
  int get ultimoPedidoId => _todos.fold(_corte, (maior, p) => p.id > maior ? p.id : maior);

  /// Esconde todos os pedidos até [ultimoPedidoId] (atendimento encerrado).
  void encerrarAtendimento(int ultimoPedidoId) {
    _corte = ultimoPedidoId;
    notifyListeners();
  }

  List<Pedido> get emAndamento => pedidos.where((p) => !p.status.finalizado).toList();
  bool get carregouUmaVez => _carregouUmaVez;
  String? get erro => _erro;

  void iniciar() => _consulta.iniciar();
  void pausar() => _consulta.pausar();
  void retomar() => _consulta.retomar();
  Future<void> atualizar() => _consulta.executar();

  void _receber(List<Pedido> lista) {
    if (_carregouUmaVez) {
      final anteriores = {for (final p in _todos) p.id: p.status};
      for (final p in lista.where((p) => p.id > _corte)) {
        final antes = anteriores[p.id];
        if (antes != null && antes != p.status) aoMudarStatus?.call(p);
      }
    }
    _todos = lista;
    _erro = null;
    _carregouUmaVez = true;
    notifyListeners();
  }

  void _falhar(ApiException e) {
    _erro = e.mensagem;
    notifyListeners();
  }

  /// Mostra o pedido recém-criado sem esperar a próxima atualização.
  void adicionar(Pedido pedido) {
    _todos = [pedido, ..._todos.where((p) => p.id != pedido.id)];
    notifyListeners();
  }

  @override
  void dispose() {
    _consulta.encerrar();
    super.dispose();
  }
}
