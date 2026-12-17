import 'package:flutter/material.dart';

import '../../../core/models/b2b_and_valuation_models.dart';
import '../../../core/services/authentic_valuation_and_b2b_service.dart';
import '../../../core/ui/design_system/design_system.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';

/// Card integrado ao `PropertyPassportScreen` para:
/// 1. Cronograma Preventivo ABNT NBR 5674 (6 sistemas prediais);
/// 2. Portal Institucional B2B (Condomínios, Imobiliárias e Seguradoras) + Verificador SHA-256 Zero-PII.
class B2bAbntPassportPortalCard extends StatelessWidget {
  const B2bAbntPassportPortalCard({
    super.key,
    this.defaultPropertyLabel,
  });

  final String? defaultPropertyLabel;

  void _openPreventiveSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AbntPreventiveScheduleSheet(
        initialPropertyLabel: defaultPropertyLabel,
      ),
    );
  }

  void _openB2bPortalSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const B2bInstitutionalPortalAndVerifierSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return AppCard(
      key: const ValueKey<String>('b2b-abnt-passport-portal-card'),
      variant: AppCardVariant.outlined,
      borderColor: tk.clientAccent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.domain_verification_rounded, size: 20, color: tk.clientAccentInk),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: Text(
                  'Preventiva ABNT & Portal B2B (Condomínios e Imobiliárias)',
                  style: AppType.titleSm.copyWith(color: tk.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
          Text(
            'Programe revisões preventivas exigidas pela ABNT NBR 5674 ou valide selos criptográficos SHA-256 para vistorias locatícias e apólices patrimoniais (Zero-PII LGPD).',
            style: AppType.bodySm.copyWith(color: tk.textMuted),
          ),
          const SizedBox(height: AppSpace.s12),
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: [
              AppButton(
                key: const ValueKey<String>('open-abnt-preventive-sheet-btn'),
                label: 'Cronograma Preventivo ABNT',
                icon: Icons.event_repeat_rounded,
                variant: AppButtonVariant.secondary,
                compact: true,
                expand: false,
                onPressed: () => _openPreventiveSheet(context),
              ),
              AppButton(
                key: const ValueKey<String>('open-b2b-verifier-portal-btn'),
                label: 'Verificador SHA-256 & Planos B2B',
                icon: Icons.verified_rounded,
                variant: AppButtonVariant.secondary,
                compact: true,
                expand: false,
                onPressed: () => _openB2bPortalSheet(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal de agendamento do Cronograma Preventivo Predial ABNT NBR 5674.
class AbntPreventiveScheduleSheet extends StatefulWidget {
  const AbntPreventiveScheduleSheet({
    super.key,
    this.initialPropertyLabel,
  });

  final String? initialPropertyLabel;

  @override
  State<AbntPreventiveScheduleSheet> createState() =>
      _AbntPreventiveScheduleSheetState();
}

class _AbntPreventiveScheduleSheetState
    extends State<AbntPreventiveScheduleSheet> {
  final _service = AuthenticValuationAndB2bService();
  late final TextEditingController _propertyCtrl = TextEditingController(
    text: (widget.initialPropertyLabel ?? '').trim().isEmpty
        ? 'Imóvel Principal'
        : widget.initialPropertyLabel!.trim(),
  );
  PreventiveBuildingSystem _selectedSystem =
      PreventiveBuildingSystem.eletricaQuadroDr;
  bool _saving = false;
  String? _confirmationBanner;

  @override
  void dispose() {
    _propertyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSchedule() async {
    final label = _propertyCtrl.text.trim();
    if (label.length < 3) {
      AppSnackbar.show(
        context,
        'Informe a identificação do imóvel (mín. 3 caracteres).',
        kind: AppSnackKind.error,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final res = await _service.upsertPreventiveSchedule(
        propertyLabel: label,
        system: _selectedSystem,
      );
      final dueIso = (res['next_due_at'] ?? '').toString();
      final dueDt = DateTime.tryParse(dueIso)?.toLocal();
      final formattedDate = dueDt != null ? dateShort(dueDt) : 'programada';
      if (!mounted) return;
      setState(() {
        _confirmationBanner =
            'Revisão preventiva "${_selectedSystem.labelPtBr}" programada para $formattedDate (ciclo de ${_selectedSystem.recommendedMonths} meses).';
      });
    } catch (e) {
      if (mounted) {
        AppSnackbar.show(context, friendlyError(e), kind: AppSnackKind.error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.s16,
        AppSpace.s16,
        AppSpace.s16,
        MediaQuery.of(context).viewInsets.bottom + AppSpace.s24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cronograma Preventivo ABNT NBR 5674',
              style: AppType.title.copyWith(color: tk.text),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              'Mantenha a garantia patrimonial ativa com alertas automáticos de revisão predial.',
              style: AppType.bodySm.copyWith(color: tk.textMuted),
            ),
            const SizedBox(height: AppSpace.s16),
            AppTextField(
              controller: _propertyCtrl,
              hint: 'Ex: Apto 302 — Centro ou Condomínio Solar',
            ),
            const SizedBox(height: AppSpace.s12),
            Text(
              'Sistema predial normatizado',
              style: AppType.bodyStrong.copyWith(color: tk.text),
            ),
            const SizedBox(height: AppSpace.s8),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (final sys in PreventiveBuildingSystem.values)
                  ChoiceChip(
                    label: Text(
                      '${sys.labelPtBr} (${sys.recommendedMonths}m)',
                      style: AppType.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _selectedSystem == sys ? tk.onAccent : tk.text,
                      ),
                    ),
                    selected: _selectedSystem == sys,
                    selectedColor: tk.accent,
                    onSelected: (_) => setState(() => _selectedSystem = sys),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s12),
            Text(
              'Investimento preventivo estimado de mão de obra: ${brl(_selectedSystem.defaultEstimatedLaborCents / 100.0)}',
              style: AppType.bodySm.copyWith(color: tk.textMuted),
            ),
            if (_confirmationBanner != null) ...[
              const SizedBox(height: AppSpace.s12),
              InfoBanner(_confirmationBanner!, tone: BannerTone.info),
            ],
            const SizedBox(height: AppSpace.s16),
            AppButton(
              label: _saving ? 'Programando...' : 'Programar Revisão Preventiva',
              icon: Icons.check_circle_outline_rounded,
              onPressed: _saving ? null : _saveSchedule,
            ),
          ],
        ),
      ),
    );
  }
}

/// Portal B2B Institucional: Verificador SHA-256 Zero-PII + Cotador/Adesão SaaS B2B.
class B2bInstitutionalPortalAndVerifierSheet extends StatefulWidget {
  const B2bInstitutionalPortalAndVerifierSheet({super.key});

  @override
  State<B2bInstitutionalPortalAndVerifierSheet> createState() =>
      _B2bInstitutionalPortalAndVerifierSheetState();
}

class _B2bInstitutionalPortalAndVerifierSheetState
    extends State<B2bInstitutionalPortalAndVerifierSheet> {
  final _service = AuthenticValuationAndB2bService();
  final _certCodeCtrl = TextEditingController();
  final _shaSealCtrl = TextEditingController();

  B2bPlanTier _plan = B2bPlanTier.condominioEssencial;
  B2bBillingCycle _cycle = B2bBillingCycle.annual;
  bool _verifying = false;
  AbntCertificateVerificationResult? _verifyResult;

  @override
  void dispose() {
    _certCodeCtrl.dispose();
    _shaSealCtrl.dispose();
    super.dispose();
  }

  Future<void> _runVerification() async {
    setState(() => _verifying = true);
    try {
      final res = await _service.verifyAbntCertificate(
        certificateCode: _certCodeCtrl.text,
        sha256Seal: _shaSealCtrl.text,
      );
      if (mounted) setState(() => _verifyResult = res);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final quote = AuthenticValuationAndB2bService.quoteB2bSubscription(
      plan: _plan,
      cycle: _cycle,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.s16,
        AppSpace.s16,
        AppSpace.s16,
        MediaQuery.of(context).viewInsets.bottom + AppSpace.s24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verificador Criptográfico Zero-PII & SaaS B2B',
              style: AppType.title.copyWith(color: tk.text),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              'Auditoria pública de certificados ABNT NBR 5674 sem expor dados pessoais (LGPD) e planos corporativos recorrentes.',
              style: AppType.bodySm.copyWith(color: tk.textMuted),
            ),
            const SizedBox(height: AppSpace.s16),
            Text(
              '1. Verificar Autenticidade de Certificado Forense',
              style: AppType.bodyStrong.copyWith(color: tk.text),
            ),
            const SizedBox(height: AppSpace.s8),
            AppTextField(
              controller: _certCodeCtrl,
              hint: 'Código do Certificado (ex: CERT-DSP-2026-0001)',
            ),
            const SizedBox(height: AppSpace.s8),
            AppTextField(
              controller: _shaSealCtrl,
              hint: 'Selo SHA-256 completo (opcional)',
            ),
            const SizedBox(height: AppSpace.s8),
            AppButton(
              key: const ValueKey<String>('verify-abnt-cert-submit-btn'),
              label: _verifying ? 'Auditando selo...' : 'Auditar Selo SHA-256',
              variant: AppButtonVariant.secondary,
              compact: true,
              onPressed: _verifying ? null : _runVerification,
            ),
            if (_verifyResult != null) ...[
              const SizedBox(height: AppSpace.s8),
              InfoBanner(
                _verifyResult!.verified
                    ? 'Selo autêntico confirmado (${_verifyResult!.verdict}) • Norma ${_verifyResult!.standard} • Zero-PII LGPD.'
                    : 'Resultado da auditoria: ${_verifyResult!.verdict} (${_verifyResult!.standard}).',
                tone: _verifyResult!.verified ? BannerTone.success : BannerTone.warning,
              ),
            ],
            const Divider(height: AppSpace.s24),
            Text(
              '2. Planos Corporativos Recorrentes (Condomínios, Imobiliárias e Seguradoras)',
              style: AppType.bodyStrong.copyWith(color: tk.text),
            ),
            const SizedBox(height: AppSpace.s8),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (final p in B2bPlanTier.values)
                  ChoiceChip(
                    label: Text(
                      p.title,
                      style: AppType.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _plan == p ? tk.onAccent : tk.text,
                      ),
                    ),
                    selected: _plan == p,
                    selectedColor: tk.accent,
                    onSelected: (_) => setState(() => _plan = p),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s8),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (final c in B2bBillingCycle.values)
                  ChoiceChip(
                    label: Text(
                      c.labelPtBr,
                      style: AppType.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _cycle == c ? tk.onAccent : tk.text,
                      ),
                    ),
                    selected: _cycle == c,
                    selectedColor: tk.accent,
                    onSelected: (_) => setState(() => _cycle = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s12),
            AppCard(
              variant: AppCardVariant.tonal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mensalidade Equivalente (MRR): ${brl(quote.mrrCents / 100.0)}/mês',
                    style: AppType.bodyStrong.copyWith(color: tk.text),
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Text(
                    'Contrato Anualizado (ARR): ${brl(quote.arrEquivalentCents / 100.0)}/ano • Até ${_plan.includedProperties} imóveis cobertos',
                    style: AppType.caption.copyWith(color: tk.textMuted),
                  ),
                  if (quote.annualSavingsCents > 0) ...[
                    const SizedBox(height: AppSpace.s4),
                    Text(
                      'Economia anual fidelizada: ${brl(quote.annualSavingsCents / 100.0)}',
                      style: AppType.caption.copyWith(
                        color: tk.successInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
