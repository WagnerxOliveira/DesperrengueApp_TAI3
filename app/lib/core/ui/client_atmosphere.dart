import 'package:flutter/material.dart';

import 'app_tokens.dart';
import 'design_system/tokens/app_space.dart';

/// Fundo atmosférico **Santuário do Lar** para as telas ativas do Modo Cliente.
///
/// Aplica uma aura radial ultra-suave em Turquesa Guardião no topo (sensação de
/// respiro, calma e controle) e um sussurro esmeralda discreto no rodapé
/// (segurança financeira/custódia), totalmente estático e isolado em
/// [RepaintBoundary] (zero custo por frame; preserva contraste WCAG AA+/AAA).
class ClientAmbientBackdrop extends StatelessWidget {
  const ClientAmbientBackdrop({
    super.key,
    required this.child,
    this.intense = false,
  });

  final Widget child;

  /// Aumenta discretamente a aura (ex.: telas de celebração ou radar calmo).
  final bool intense;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final topAlpha = tk.isDark
        ? (intense ? 0.16 : 0.11)
        : (intense ? 0.085 : 0.055);
    final bottomAlpha = tk.isDark
        ? (intense ? 0.08 : 0.05)
        : (intense ? 0.04 : 0.025);

    return ColoredBox(
      color: tk.background,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.20, -1.08),
                            radius: 1.15,
                            colors: [
                              tk.accent.withValues(alpha: topAlpha),
                              tk.accent.withValues(alpha: topAlpha * 0.32),
                              tk.accent.withValues(alpha: 0),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0.90, 1.06),
                            radius: 0.95,
                            colors: [
                              tk.success.withValues(alpha: bottomAlpha),
                              tk.success.withValues(alpha: 0),
                            ],
                            stops: const [0.0, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Decorações editoriais calibradas para o Modo Cliente (claro e escuro),
/// garantindo contraste WCAG AA+/AAA em **todas** as paradas de gradiente.
abstract final class ClientAtmosphere {
  /// Cartão Herói da Home ("Resolva seu desperrengue!"): gradiente acetinado
  /// entre `card` e `accentSoft` no claro, e `accentSoft` → `card` no escuro.
  static BoxDecoration heroCardDecoration(AppTokens tk) => BoxDecoration(
        borderRadius: BorderRadius.circular(AppGeometry.heroRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tk.isDark
              ? [tk.accentSoft, tk.card]
              : [tk.card, tk.accentSoft],
        ),
        border: Border.all(
          color: tk.accent.withValues(alpha: tk.isDark ? 0.36 : 0.24),
        ),
        boxShadow: tk.elevation(2),
      );

  /// Cartão Herói da Carteira do Cliente: superfície fiduciária calma com
  /// contraste AAA para valores monetários.
  static BoxDecoration walletHeroDecoration(AppTokens tk) => BoxDecoration(
        borderRadius: BorderRadius.circular(AppGeometry.heroRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tk.isDark
              ? [tk.raised, tk.card]
              : [tk.card, tk.surface],
        ),
        border: Border.all(
          color: tk.accent.withValues(alpha: tk.isDark ? 0.30 : 0.20),
        ),
        boxShadow: tk.elevation(2),
      );

  /// Cor de fundo do `SliverAppBar` do Perfil Público do Profissional visto
  /// pelo Cliente. No escuro usa Obsidiana-Turquesa profunda (elimina o bloco
  /// neon ofuscante `#2DD4BF`); no claro usa Teal Arquitetônico.
  static Color profileBannerBackground(AppTokens tk) =>
      tk.isDark ? tk.clientSoft : tk.clientAccent;

  /// Cor de texto/ícone do `SliverAppBar` do Perfil Público do Profissional.
  static Color profileBannerForeground(AppTokens tk) =>
      tk.isDark ? tk.text : Colors.white;

  /// Gradiente do cabeçalho do Perfil Público do Profissional (todas as
  /// paradas mantêm contraste ≥ 5,4:1 no claro e ≥ 11:1 no escuro).
  static BoxDecoration profileBannerDecoration(AppTokens tk) => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tk.isDark
              ? [
                  tk.clientSoft,
                  Color.alphaBlend(
                    tk.clientAccent.withValues(alpha: 0.16),
                    tk.card,
                  ),
                ]
              : [
                  tk.clientAccent,
                  tk.clientAccentInk,
                ],
        ),
      );

  /// Decoração do cartão de transição para o Modo Profissional no Perfil do
  /// Cliente — antecipa visualmente a paleta azul-marinho/cobalto do técnico.
  static BoxDecoration providerBridgeDecoration(AppTokens tk) => BoxDecoration(
        color: tk.providerSoft,
        borderRadius: BorderRadius.circular(AppGeometry.cardRadius),
        border: Border.all(
          color: tk.providerAccent.withValues(alpha: tk.isDark ? 0.36 : 0.24),
        ),
      );
}
