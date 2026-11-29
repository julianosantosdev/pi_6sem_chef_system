import 'dart:async';

import 'api/api_exception.dart';

/// Repete uma consulta à API a cada [intervalo] (polling).
///
/// A API não envia eventos para os apps (não há WebSocket/SSE), então quem
/// precisa acompanhar mudanças consulta de tempos em tempos. Esta classe cuida
/// da parte repetida dessa consulta:
///
/// - uma consulta por vez: se a anterior ainda não voltou, a nova é ignorada;
/// - [pausar] quando o app sai da tela e [retomar] quando volta;
/// - descartar a resposta de uma consulta que ficou velha ([descartarEmAndamento]).
///
/// O resultado chega em [aoReceber]; erros da API, em [aoFalhar]. Respostas
/// descartadas não chamam nenhum dos dois.
class ConsultaPeriodica<T> {
  ConsultaPeriodica({
    required this.buscar,
    required this.intervalo,
    required this.aoReceber,
    required this.aoFalhar,
  });

  final Future<T> Function() buscar;
  final Duration intervalo;
  final void Function(T resultado) aoReceber;
  final void Function(ApiException erro) aoFalhar;

  Timer? _timer;
  bool _buscando = false;
  bool _encerrada = false;

  /// Muda a cada descarte; a consulta que começou com outro valor é ignorada.
  int _geracao = 0;

  /// Se o ciclo automático está ligado.
  bool get rodando => _timer != null;

  /// Consulta agora e liga o ciclo automático.
  void iniciar() {
    if (_encerrada) return;
    executar();
    _timer ??= Timer.periodic(intervalo, (_) => executar());
  }

  /// App saiu da tela: desliga o ciclo. O Android congela o processo em
  /// segundo plano, e a consulta em andamento voltaria como timeout falso,
  /// por isso ela também é descartada.
  void pausar() {
    _timer?.cancel();
    _timer = null;
    descartarEmAndamento();
  }

  /// App voltou para a tela: consulta na hora e religa o ciclo.
  void retomar() {
    if (!rodando) iniciar();
  }

  /// Ignora a resposta da consulta em andamento (resultado e erro) e libera
  /// a próxima. Use quando algo mudou depois que ela começou, e a resposta
  /// mostraria um estado antigo.
  void descartarEmAndamento() {
    _geracao++;
    _buscando = false;
  }

  /// Consulta uma vez agora (atualização manual), sem mexer no ciclo.
  Future<void> executar() async {
    if (_buscando || _encerrada) return;
    _buscando = true;
    final geracao = _geracao;
    try {
      final resultado = await buscar();
      if (_valida(geracao)) aoReceber(resultado);
    } on ApiException catch (e) {
      if (_valida(geracao)) aoFalhar(e);
    } finally {
      if (geracao == _geracao) _buscando = false;
    }
  }

  bool _valida(int geracao) => !_encerrada && geracao == _geracao;

  /// Desliga de vez; nenhuma resposta pendente é entregue depois disso.
  void encerrar() {
    _encerrada = true;
    _timer?.cancel();
    _timer = null;
  }
}
