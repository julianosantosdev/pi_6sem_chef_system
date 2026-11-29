import 'package:material_ui/material_ui.dart';

/// Paleta do Cheff System, extraída do sistema web.
abstract final class ChefCores {
  /// Cor da marca: títulos, destaques, barra superior.
  static const vinho = Color(0xFF5D1515);

  /// Início e fim do degradê da barra superior (igual ao topo da home do web).
  static const vinhoEscuro = Color(0xFF4C1111);
  static const vinhoClaro = Color(0xFF841F1F);

  /// Fundo claro com o tom do vinho (botões tonais, seleção).
  static const vinhoSuave = Color(0xFFF4E8E8);

  /// Ação principal (Enviar, Iniciar preparo, Concluir) e status concluído.
  static const sucesso = Color(0xFF198754);

  /// Valores em dinheiro (totais, preços).
  static const dinheiro = Color(0xFF27AE60);

  /// Atenção / status "em preparo".
  static const aviso = Color(0xFFF39C14);

  /// Cancelar, excluir, erros.
  static const perigo = Color(0xFFE74C3C);

  /// Informação / status "aberto".
  static const info = Color(0xFF0D6EFD);

  /// Botões secundários ("Voltar").
  static const neutro = Color(0xFF6C757D);

  static const fundo = Color(0xFFF8F9FA);
  static const superficie = Color(0xFFFFFFFF);
  static const texto = Color(0xFF212529);
  static const textoSecundario = Color(0xFF575A5E);
  static const borda = Color(0xFFDEE2E6);
  static const bordaSuave = Color(0xFFE9ECEF);
}
