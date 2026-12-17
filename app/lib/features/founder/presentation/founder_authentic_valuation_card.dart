import 'package:flutter/material.dart';

import '../../../core/analytics/founder_dashboard_models.dart';
import '../../../core/models/b2b_and_valuation_models.dart';
import '../../../core/services/authentic_valuation_and_b2b_service.dart';
import '../../../core/utils/money.dart';
import 'founder_animations_and_shaders.dart';

/// Cartão Executivo de Auditoria de Valuation com Autenticidade Verdadeira (`v2.42.0`).
///
/// Princípios inegociáveis:
/// - **Zero Autoengano / Zero Fake Inflation**: enquanto a Tesouraria estiver em
///   `SANDBOX_PRE_CNPJ`, o run-rate comercial é estritamente `R$ 0,00` e o Valuation
///   exibido é exclusivamente o Piso Auditado de Reposição Tecnológica/IP (`R$ 1.850.000,00`).
/// - **Iconografia Soberana Exclusiva**: zero `Material Icons`, 100% `FounderIconGlyph`.
/// - **Privacidade Executiva**: respeita integralmente `privacyBlurActive` (`R$ •••••`).
class FounderAuthenticValuationCard extends StatefulWidget {
  const FounderAuthenticValuationCard({
    super.key,
    required this.treasuryState,
    required this.dreWindowNetRevenueCents,
    this.valuationOverride,
    this.privacyBlurActive = false,
  });

  final CeoBivalentTreasuryState treasuryState;
  final int dreWindowNetRevenueCents;
  final AuthenticValuationAuditSnapshot? valuationOverride;
  final bool privacyBlurActive;

  @override
  State<FounderAuthenticValuationCard> createState() =>
      _FounderAuthenticValuationCardState();
}

class _FounderAuthenticValuationCardState
    extends State<FounderAuthenticValuationCard> {
  final AuthenticValuationAndB2bService _service =
      AuthenticValuationAndB2bService();
  AuthenticValuationAuditSnapshot? _liveSnapshot;
  bool _showRoadmap50m = false;

  @override
  void initState() {
    super.initState();
    if (widget.valuationOverride == null) {
      _hydrateLiveSnapshot();
    }
  }

  @override
  void didUpdateWidget(covariant FounderAuthenticValuationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.valuationOverride == null &&
        (oldWidget.treasuryState.operatingMode !=
                widget.treasuryState.operatingMode ||
            oldWidget.dreWindowNetRevenueCents !=
                widget.dreWindowNetRevenueCents)) {
      _hydrateLiveSnapshot();
    }
  }

  Future<void> _hydrateLiveSnapshot() async {
    final mode = widget.treasuryState.isProductionSlu
        ? 'PRODUCTION_SLU'
        : 'SANDBOX_PRE_CNPJ';
    final snap = await _service.fetchLiveAuthenticValuationSnapshot(
      fallbackOperatingMode: mode,
      fallbackB2c90dPlatformFeeCents: widget.dreWindowNetRevenueCents,
    );
    if (mounted) {
      setState(() => _liveSnapshot = snap);
    }
  }

  AuthenticValuationAuditSnapshot _resolveSnapshot() {
    if (widget.valuationOverride != null) return widget.valuationOverride!;
    if (_liveSnapshot != null) return _liveSnapshot!;
    final mode = widget.treasuryState.isProductionSlu
        ? 'PRODUCTION_SLU'
        : 'SANDBOX_PRE_CNPJ';
    return AuthenticValuationAndB2bService.computeAuthenticValuationSnapshot(
      operatingMode: mode,
      b2c90dPlatformFeeCents: widget.dreWindowNetRevenueCents,
    );
  }

  String _fmt(int cents) =>
      widget.privacyBlurActive ? 'R\$ •••••' : Money.formatBrl(cents);

  @override
  Widget build(BuildContext context) {
    final snap = _resolveSnapshot();
    final isProd = snap.isProductionSlu;
    final accentColor = isProd
        ? FounderSovereignTokens.solvencyEmerald
        : FounderSovereignTokens.imperialGoldBright;

    return FounderGlassCard(
      key: const ValueKey<String>('ceo-authentic-valuation-card'),
      accentTopBarColor: accentColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FounderPrecisionBadge(
                    FounderIconGlyph.profitJCurve,
                    boxSize: 34,
                    iconSize: 16.5,
                    tintColor: accentColor,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'Valuation autêntico e rota até R\$ 50 milhões',
                      style: FounderSovereignTokens.titleStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
              Container(
                key: const ValueKey<String>('ceo-valuation-honesty-pill'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.36),
                  ),
                ),
                child: Text(
                  isProd
                      ? 'Múltiplos Auditados · SLU Ativa'
                      : 'Ativo IP Auditado · Zero Autoengano',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FounderSovereignTokens.obsidianSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: FounderSovereignTokens.goldHairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isProd
                      ? 'VALUATION DE MERCADO AUDITADO (SOMA DAS PARTES)'
                      : 'VALOR REAL HOJE (PISO AUDITADO DE REPOSIÇÃO TECNOLÓGICA / IP)',
                  style: FounderSovereignTokens.eyebrowStyle(
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _fmt(snap.authenticMarketValuationCents),
                  key: const ValueKey<String>('ceo-authentic-valuation-hero'),
                  style: FounderSovereignTokens.displayHeroStyle(
                    fontSize: 30,
                    color: FounderSovereignTokens.primaryInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  snap.stageLabelPtBr,
                  style: FounderSovereignTokens.subtitleStyle(
                    color: FounderSovereignTokens.secondaryInk,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isProd
                      ? 'Cálculo 100% lastreado em receitas líquidas liquidadas: 6,8x ARR SaaS B2B + 5,5x Fintech D+0/Rebate NF-e + 3,2x Marketplace B2C. Prova cruzada DCF 5 anos: ${_fmt(snap.dcf5YearPresentValueCents)}.'
                      : 'Modo Pré-CNPJ ativo: receita comercial auditada = R\$ 0,00 (nenhuma transação de teste é inflada como faturamento). O valor acima mede o custo real de reposição da engenharia v2.42.0 pronta (46 migrações SQL, 15 Edge Functions, biometria Argon+Carbon e motores B2B/Fintech). Referência Scorecard Pre-Seed para captação: ${_fmt(snap.preSeedScorecardLowCents)} a ${_fmt(snap.preSeedScorecardHighCents)}.',
                  style: FounderSovereignTokens.subtitleStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 560;
              final tiles = <Widget>[
                _EngineMetricTile(
                  glyph: FounderIconGlyph.shieldVerified,
                  title: 'ARR SaaS B2B (6,8x)',
                  value: _fmt(snap.b2bSaasArrCents),
                  subtitle:
                      '${snap.b2bPaidOrganizationsCount} contratos pagos · Meta R\$ 4,86 Mi',
                  accent: FounderSovereignTokens.cyberCyan,
                ),
                _EngineMetricTile(
                  glyph: FounderIconGlyph.moneySplitSankey,
                  title: 'Marketplace B2C (3,2x)',
                  value: _fmt(snap.b2cNetRevenueAnnualCents),
                  subtitle: '13,5% líq. anualizado · Meta R\$ 3,86 Mi',
                  accent: FounderSovereignTokens.imperialGoldBright,
                ),
                _EngineMetricTile(
                  glyph: FounderIconGlyph.pixDiamond,
                  title: 'Fintech D+0 & Rebate (5,5x)',
                  value: _fmt(snap.fintechAndRebateAnnualCents),
                  subtitle: 'Spread 2,2% + NF-e B2B · Meta R\$ 895 mil',
                  accent: FounderSovereignTokens.solvencyEmerald,
                ),
              ];
              if (narrow) {
                return Column(
                  children: <Widget>[
                    tiles[0],
                    const SizedBox(height: 8),
                    tiles[1],
                    const SizedBox(height: 8),
                    tiles[2],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: tiles[0]),
                  const SizedBox(width: 8),
                  Expanded(child: tiles[1]),
                  const SizedBox(width: 8),
                  Expanded(child: tiles[2]),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FounderSovereignTokens.obsidianSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: FounderSovereignTokens.crispBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Progresso real rumo a R\$ 50.000.000,00',
                        style: FounderSovereignTokens.titleStyle(fontSize: 13.5),
                      ),
                    ),
                    Text(
                      widget.privacyBlurActive
                          ? '•••%'
                          : '${snap.progressTo50mPct.toStringAsFixed(2)}%',
                      style: FounderSovereignTokens.monoMetric(
                        fontSize: 14,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 7,
                    value: (snap.progressTo50mPct / 100.0).clamp(0.02, 1.0),
                    backgroundColor: FounderSovereignTokens.obsidianRaised,
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Distância auditada até R\$ 50 Mi: ${_fmt(snap.remainingGapTo50mCents)} · Faltam ~${snap.remainingEquivalentB2bContracts} contratos médios B2B e ~${snap.remainingEquivalentMonthlyB2cOrders} chamados B2C/mês em operação SLU.',
                  style: FounderSovereignTokens.subtitleStyle(fontSize: 11.8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            key: const ValueKey<String>('ceo-toggle-50m-roadmap-btn'),
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _showRoadmap50m = !_showRoadmap50m),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: <Widget>[
                  FounderPrecisionIcon(
                    _showRoadmap50m
                        ? FounderIconGlyph.chevronUp
                        : FounderIconGlyph.chevronDown,
                    size: 16,
                    color: FounderSovereignTokens.imperialGoldBright,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _showRoadmap50m
                          ? 'Ocultar plano executivo auditado até R\$ 50 milhões'
                          : 'Ver os 3 marcos de mercado que destravam R\$ 50 milhões',
                      style: FounderSovereignTokens.titleStyle(
                        fontSize: 13,
                        color: FounderSovereignTokens.imperialGoldBright,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showRoadmap50m) ...<Widget>[
            const SizedBox(height: 8),
            const _MilestoneStepRow(
              badge: '1',
              title: 'Ativação Jurídica SLU + Conta Mestre Produção (Poços de Caldas/MG)',
              detail:
                  'Registrar CNPJ SLU (CNAEs 6319-4/00 e 8211-3/00), Inscrição Municipal ISS 2%–5% e virar chave SANDBOX_PRE_CNPJ -> PRODUCTION_SLU.',
            ),
            const SizedBox(height: 8),
            const _MilestoneStepRow(
              badge: '2',
              title: 'Escala SaaS B2B ABNT NBR 5674 (R\$ 4,86 Mi ARR × 6,8 = R\$ 33,05 Mi)',
              detail:
                  'Contratar ~300 condomínios, 45 imobiliárias e 3 seguradoras usando o Passaporte Predial Preventivo e o Verificador SHA-256 Zero-PII.',
            ),
            const SizedBox(height: 8),
            const _MilestoneStepRow(
              badge: '3',
              title: 'Densidade Regional B2C + Fintech D+0 & Rebate NF-e (+R\$ 17,26 Mi)',
              detail:
                  'Atingir ~10.575 serviços/mês em 8–12 polos regionais (R\$ 3,86 Mi líq. × 3,2) + R\$ 895 mil/ano em Antecipação D+0 (2,2%) e Rebate B2B (0% p/ prestador, × 5,5) = R\$ 50,31 milhões.',
            ),
          ],
        ],
      ),
    );
  }
}

class _EngineMetricTile extends StatelessWidget {
  const _EngineMetricTile({
    required this.glyph,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.accent,
  });

  final FounderIconGlyph glyph;
  final String title;
  final String value;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: FounderSovereignTokens.obsidianSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FounderSovereignTokens.crispBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              FounderPrecisionIcon(glyph, size: 15, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: FounderSovereignTokens.titleStyle(
                    fontSize: 12,
                    color: FounderSovereignTokens.secondaryInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: FounderSovereignTokens.monoMetric(
              fontSize: 16.5,
              color: FounderSovereignTokens.primaryInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: FounderSovereignTokens.subtitleStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _MilestoneStepRow extends StatelessWidget {
  const _MilestoneStepRow({
    required this.badge,
    required this.title,
    required this.detail,
  });

  final String badge;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: FounderSovereignTokens.obsidianSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: FounderSovereignTokens.crispBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: FounderSovereignTokens.imperialGoldSoft,
              shape: BoxShape.circle,
              border: Border.all(color: FounderSovereignTokens.goldHairline),
            ),
            child: Text(
              badge,
              style: FounderSovereignTokens.monoMetric(
                fontSize: 11.5,
                color: FounderSovereignTokens.imperialGoldBright,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: FounderSovereignTokens.titleStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: FounderSovereignTokens.subtitleStyle(fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
