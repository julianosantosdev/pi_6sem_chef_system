import 'package:material_ui/material_ui.dart';

/// Chapéu do logo do Cheff System.
///
/// Use [ChefLogo.branco] sobre fundos escuros (barra vinho) e [ChefLogo.vermelho]
/// sobre fundos claros.
class ChefLogo extends StatelessWidget {
  const ChefLogo.branco({super.key, this.altura = 28}) : _arquivo = 'assets/chapeu_branco.png';
  const ChefLogo.vermelho({super.key, this.altura = 28}) : _arquivo = 'assets/chapeu.png';

  final double altura;
  final String _arquivo;

  @override
  Widget build(BuildContext context) {
    return Image.asset(_arquivo, package: 'chef_ui', height: altura, semanticLabel: 'Cheff System');
  }
}

/// Título de AppBar com o chapéu à esquerda.
class TituloComLogo extends StatelessWidget {
  const TituloComLogo(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ChefLogo.branco(),
        const SizedBox(width: 12),
        Flexible(child: Text(texto, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
