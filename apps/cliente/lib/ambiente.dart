import 'package:chef_core/chef_core.dart';

import 'mesa/config_mesa.dart';

/// Dependências compartilhadas pelas telas do app.
class Ambiente {
  const Ambiente({
    required this.api,
    required this.config,
    required this.pinAtendente,
    this.intervaloAtualizacao = const Duration(seconds: 5),
  });

  final ChefApi api;
  final ConfigMesa config;

  /// PIN do modo atendente (encerrar atendimento, trocar mesa).
  final String pinAtendente;

  final Duration intervaloAtualizacao;
}
