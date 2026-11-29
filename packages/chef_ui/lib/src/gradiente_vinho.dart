import 'package:material_ui/material_ui.dart';

import 'chef_cores.dart';

/// Degradê vinho do topo da home do web. Use no `flexibleSpace` da AppBar:
///
/// ```dart
/// AppBar(title: ..., flexibleSpace: const GradienteVinho())
/// ```
class GradienteVinho extends StatelessWidget {
  const GradienteVinho({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ChefCores.vinhoEscuro, ChefCores.vinho, ChefCores.vinhoClaro],
        ),
      ),
    );
  }
}
