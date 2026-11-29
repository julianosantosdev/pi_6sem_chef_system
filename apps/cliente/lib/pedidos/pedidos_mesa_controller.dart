import 'dart:async';

import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

/// Pedidos da mesa, recarregados a cada [intervalo] para acompanhar o preparo.
///
/// A cozinha muda o status pela API; como a API não envia eventos para o app,
/// o app consulta `GET /pedidos?mesaId=` periodicamente.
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

  /// Todos os pedidos da mesa na API, inclusive de atendimentos anteriores.
  List<Pedido> _todos = const [];

  /// Pedidos com id até aqui são de atendimentos já encerrados e não aparecem.
  int _corte;
  bool _carregouUmaVez = false;
  bool _buscando = false;
  String? _erro;
  Timer? _timer;
  bool _descartado = false;

  /// Incrementado ao pausar; a requisição que ficou congelada em segundo plano
  /// é ignorada (resultado e erro) e não bloqueia as próximas.
  int _geracao = 0;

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

  void iniciar() {
    atualizar();
    _timer ??= Timer.periodic(intervalo, (_) => atualizar());
  }

  /// App saiu da tela: para de consultar a API. O Android congela o processo
  /// em segundo plano, e uma requisição em andamento voltaria como timeout falso.
  void pausar() {
    _timer?.cancel();
    _timer = null;
    _geracao++;
    _buscando = false;
  }

  /// App voltou para a tela: atualiza na hora e retoma o ciclo.
  void retomar() {
    if (_timer == null && !_descartado) iniciar();
  }

  Future<void> atualizar() async {
    if (_buscando || _descartado) return;
    _buscando = true;
    final geracao = _geracao;
    try {
      final lista = await _api.listarPedidos(mesaId: mesa.id);
      if (_descartado || geracao != _geracao) return;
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
    } on ApiException catch (e) {
      if (_descartado || geracao != _geracao) return;
      _erro = e.mensagem;
    } finally {
      if (geracao == _geracao) _buscando = false;
      if (!_descartado) notifyListeners();
    }
  }

  /// Mostra o pedido recém-criado sem esperar a próxima atualização.
  void adicionar(Pedido pedido) {
    _todos = [pedido, ..._todos.where((p) => p.id != pedido.id)];
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _timer?.cancel();
    super.dispose();
  }
}
