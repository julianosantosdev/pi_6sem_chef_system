import 'package:material_ui/material_ui.dart';

/// Chama [pausar] quando o app sai da tela e [retomar] quando volta.
///
/// Usado para desligar a atualização automática (polling) em segundo plano:
/// o Android congela o processo, e a consulta em andamento voltaria como
/// timeout falso ao reabrir o app.
class PausaEmSegundoPlano extends StatefulWidget {
  const PausaEmSegundoPlano({super.key, required this.pausar, required this.retomar, required this.child});

  final VoidCallback pausar;
  final VoidCallback retomar;
  final Widget child;

  @override
  State<PausaEmSegundoPlano> createState() => _PausaEmSegundoPlanoState();
}

class _PausaEmSegundoPlanoState extends State<PausaEmSegundoPlano> {
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onHide: () => widget.pausar(), onShow: () => widget.retomar());
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
