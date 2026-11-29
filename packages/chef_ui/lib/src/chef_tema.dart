import 'package:material_ui/material_ui.dart';

import 'chef_cores.dart';

/// Tema único (claro) dos apps do Cheff System.
abstract final class ChefTema {
  /// Fontes declaradas num pacote são referenciadas com o prefixo `packages/<pacote>/`.
  static const fonte = 'packages/chef_ui/Poppins';

  static ThemeData claro() {
    final cores = ColorScheme.fromSeed(seedColor: ChefCores.vinho).copyWith(
      primary: ChefCores.vinho,
      onPrimary: Colors.white,
      secondary: ChefCores.sucesso,
      onSecondary: Colors.white,
      // Botões "tonais" (ex.: + do cardápio): tom claro do vinho em vez do rosa do fromSeed.
      secondaryContainer: ChefCores.vinhoSuave,
      onSecondaryContainer: ChefCores.vinho,
      error: ChefCores.perigo,
      onError: Colors.white,
      surface: ChefCores.superficie,
      onSurface: ChefCores.texto,
      onSurfaceVariant: ChefCores.textoSecundario,
      // Superfícies neutras (o fromSeed deixaria tudo levemente rosado).
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: ChefCores.fundo,
      surfaceContainer: ChefCores.fundo,
      surfaceContainerHigh: ChefCores.bordaSuave,
      surfaceContainerHighest: ChefCores.borda,
      outline: ChefCores.borda,
      outlineVariant: ChefCores.bordaSuave,
    );

    final base = ThemeData(colorScheme: cores, fontFamily: fonte);
    final textos = base.textTheme.apply(bodyColor: ChefCores.texto, displayColor: ChefCores.texto);
    final raio8 = BorderRadius.circular(8);

    return base.copyWith(
      scaffoldBackgroundColor: ChefCores.fundo,
      textTheme: textos,
      appBarTheme: AppBarTheme(
        backgroundColor: ChefCores.vinho,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textos.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        actionsIconTheme: const IconThemeData(color: Colors.white),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        dividerColor: Colors.transparent,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        labelStyle: textos.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textos.titleSmall,
      ),
      cardTheme: CardThemeData(
        color: ChefCores.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: ChefCores.bordaSuave),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ChefCores.sucesso,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: raio8),
          textStyle: textos.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ChefCores.neutro,
          side: const BorderSide(color: ChefCores.borda),
          shape: RoundedRectangleBorder(borderRadius: raio8),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ChefCores.vinho,
          shape: RoundedRectangleBorder(borderRadius: raio8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: raio8,
          borderSide: const BorderSide(color: ChefCores.borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: raio8,
          borderSide: const BorderSide(color: ChefCores.borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: raio8,
          borderSide: const BorderSide(color: ChefCores.vinho, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ChefCores.vinho.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? ChefCores.vinho : ChefCores.textoSecundario),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => textos.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected) ? ChefCores.vinho : ChefCores.textoSecundario,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
      dialogTheme: const DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ChefCores.texto,
        contentTextStyle: textos.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: ChefCores.aviso,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: raio8),
      ),
      badgeTheme: const BadgeThemeData(backgroundColor: ChefCores.perigo, textColor: Colors.white),
      dividerTheme: const DividerThemeData(color: ChefCores.borda, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: ChefCores.vinho),
    );
  }
}
