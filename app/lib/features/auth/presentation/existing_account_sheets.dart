import 'package:flutter/material.dart';

import '../../../core/ui/design_system/design_system.dart';
import 'widgets/account_sheet_illustrations.dart';

/// Ações possíveis ao interagir com [ExistingAccountDetectedSheet].
enum ExistingAccountSheetAction {
  goToLogin,
  recoverPassword,
  useOtherEmail,
}

/// Ações possíveis ao interagir com [PendingVerificationDetectedSheet].
enum PendingVerificationSheetAction {
  resendAndVerify,
  back,
}

/// Ações possíveis ao interagir com [ExistingCpfAccountSheet].
enum ExistingCpfSheetAction {
  signOutAndGoLogin,
  reviewCpfDigits,
}

class _ProtectionKickerChip extends StatelessWidget {
  const _ProtectionKickerChip({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppGeometry.pillRadius),
          border: Border.all(color: foreground.withValues(alpha: 0.28)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s12,
            vertical: AppSpace.s4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: foreground),
              const SizedBox(width: AppSpace.s8),
              Flexible(
                child: Text(
                  label,
                  style: AppType.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdentityCredentialCard extends StatelessWidget {
  const _IdentityCredentialCard({
    super.key,
    required this.glyph,
    required this.overline,
    required this.value,
    required this.accentColor,
    required this.softFillColor,
    this.tabular = false,
    this.showVerifiedBadge = false,
  });

  final AccountTileGlyph glyph;
  final String overline;
  final String value;
  final Color accentColor;
  final Color softFillColor;
  final bool tabular;
  final bool showVerifiedBadge;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final showTrailing = showVerifiedBadge && !context.layout.isLargeText;
    final valueStyle = (tabular
            ? AppType.tabular(AppType.titleSm)
            : AppType.bodyStrong)
        .copyWith(color: tk.text);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tk.surface,
        borderRadius: BorderRadius.circular(AppGeometry.itemRadius),
        border: Border.all(
          color: accentColor.withValues(alpha: tk.isDark ? 0.30 : 0.24),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s12,
          vertical: AppSpace.s12,
        ),
        child: Row(
          children: [
            AccountDuotoneIconTile(
              glyph: glyph,
              accentColor: accentColor,
              softFillColor: softFillColor,
              size: 40,
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    overline,
                    style: AppType.overline.copyWith(color: tk.textMuted),
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Text(value, style: valueStyle),
                ],
              ),
            ),
            if (showTrailing) ...[
              const SizedBox(width: AppSpace.s8),
              AccountDuotoneIconTile(
                glyph: AccountTileGlyph.activeProtection,
                accentColor: tk.successInk,
                softFillColor: tk.successSoft,
                size: 32,
                radius: 10,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SecurityFeatureRow extends StatelessWidget {
  const _SecurityFeatureRow({
    required this.glyph,
    required this.accentColor,
    required this.softFillColor,
    required this.title,
    required this.description,
  });

  final AccountTileGlyph glyph;
  final Color accentColor;
  final Color softFillColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AccountDuotoneIconTile(
          glyph: glyph,
          accentColor: accentColor,
          softFillColor: softFillColor,
          size: 38,
        ),
        const SizedBox(width: AppSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppType.bodyStrong.copyWith(color: tk.text),
              ),
              const SizedBox(height: AppSpace.s2),
              Text(
                description,
                style: AppType.bodySm.copyWith(color: tk.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bottom-sheet exibido quando o usuário tenta criar uma nova conta com um
/// e-mail que já possui cadastro confirmado no Desperrengue.
class ExistingAccountDetectedSheet extends StatelessWidget {
  const ExistingAccountDetectedSheet({
    super.key = const Key('existing-account-detected-sheet'),
    required this.email,
    this.onGoToLogin,
    this.onRecoverPassword,
    this.onUseOtherEmail,
  });

  final String email;
  final VoidCallback? onGoToLogin;
  final VoidCallback? onRecoverPassword;
  final VoidCallback? onUseOtherEmail;

  static Future<ExistingAccountSheetAction?> show(
    BuildContext context, {
    required String email,
    VoidCallback? onGoToLogin,
    VoidCallback? onRecoverPassword,
    VoidCallback? onUseOtherEmail,
  }) {
    return AppSheet.show<ExistingAccountSheetAction>(
      context,
      builder: (_) => ExistingAccountDetectedSheet(
        email: email,
        onGoToLogin: onGoToLogin,
        onRecoverPassword: onRecoverPassword,
        onUseOtherEmail: onUseOtherEmail,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final cleanEmail = email.trim();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.s4),
        const Center(
          child: AccountSheetHeroEmblem(
            kind: AccountEmblemKind.verifiedAccount,
          ),
        ),
        const SizedBox(height: AppSpace.s12),
        Semantics(
          header: true,
          child: Text(
            'Você já possui uma conta no Desperrengue',
            textAlign: TextAlign.center,
            style: AppType.headline.copyWith(color: tk.text),
          ),
        ),
        if (cleanEmail.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s16),
          _IdentityCredentialCard(
            glyph: AccountTileGlyph.mailEnvelope,
            overline: 'CONTA LOCALIZADA',
            value: cleanEmail,
            accentColor: tk.accentInk,
            softFillColor: tk.accentSoft,
          ),
        ],
        const SizedBox(height: AppSpace.s16),
        Text(
          'Este e-mail já está cadastrado na plataforma. Por segurança dos seus dados, não é possível criar um segundo cadastro para a mesma conta.',
          textAlign: TextAlign.center,
          style: AppType.bodySm.copyWith(color: tk.textMuted),
        ),
        const SizedBox(height: AppSpace.s16),
        AppCard(
          key: const Key('existing-account-dual-mode-tip'),
          variant: AppCardVariant.tonal,
          color: tk.successSoft,
          borderColor: tk.successInk.withValues(alpha: 0.28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccountDuotoneIconTile(
                glyph: AccountTileGlyph.dualProfiles,
                accentColor: tk.successInk,
                softFillColor: tk.card,
                size: 38,
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: Text(
                  'Quer usar como Cliente e também como Profissional? Você não precisa criar outra conta! Entre na sua conta atual e alterne de perfil com apenas 1 toque.',
                  style: AppType.bodySm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: tk.text,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s24),
        AppButton(
          key: const Key('btn-existing-account-go-login'),
          label: 'Entrar na minha conta',
          icon: Icons.login_rounded,
          trailingArrow: true,
          onPressed: () {
            if (onGoToLogin != null) {
              onGoToLogin!();
            } else {
              Navigator.of(
                context,
              ).maybePop(ExistingAccountSheetAction.goToLogin);
            }
          },
        ),
        const SizedBox(height: AppSpace.s12),
        AppButton(
          key: const Key('btn-existing-account-recover-password'),
          label: 'Esqueci minha senha',
          icon: Icons.lock_reset_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: () {
            if (onRecoverPassword != null) {
              onRecoverPassword!();
            } else {
              Navigator.of(
                context,
              ).maybePop(ExistingAccountSheetAction.recoverPassword);
            }
          },
        ),
        const SizedBox(height: AppSpace.s8),
        AppPressScale(
          child: TextButton(
            key: const Key('btn-existing-account-use-other-email'),
            onPressed: () {
              if (onUseOtherEmail != null) {
                onUseOtherEmail!();
              } else {
                Navigator.of(
                  context,
                ).maybePop(ExistingAccountSheetAction.useOtherEmail);
              }
            },
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, AppGeometry.minTarget),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppGeometry.buttonRadius),
              ),
              foregroundColor: tk.accentInk,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.alternate_email_rounded,
                  size: 18,
                  color: tk.accentInk,
                ),
                const SizedBox(width: AppSpace.s8),
                Flexible(
                  child: Text(
                    'Usar outro e-mail',
                    textAlign: TextAlign.center,
                    style: AppType.button.copyWith(color: tk.accentInk),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bottom-sheet exibido quando o e-mail informado já iniciou cadastro, mas
/// ainda aguarda confirmação do código de 6 dígitos (OTP).
class PendingVerificationDetectedSheet extends StatelessWidget {
  const PendingVerificationDetectedSheet({
    super.key = const Key('pending-verification-detected-sheet'),
    required this.email,
    this.onResendAndVerify,
    this.onBack,
  });

  final String email;
  final VoidCallback? onResendAndVerify;
  final VoidCallback? onBack;

  static Future<PendingVerificationSheetAction?> show(
    BuildContext context, {
    required String email,
    VoidCallback? onResendAndVerify,
    VoidCallback? onBack,
  }) {
    return AppSheet.show<PendingVerificationSheetAction>(
      context,
      builder: (_) => PendingVerificationDetectedSheet(
        email: email,
        onResendAndVerify: onResendAndVerify,
        onBack: onBack,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final cleanEmail = email.trim();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.s4),
        const Center(
          child: AccountSheetHeroEmblem(
            kind: AccountEmblemKind.pendingEmail,
          ),
        ),
        const SizedBox(height: AppSpace.s12),
        Semantics(
          header: true,
          child: Text(
            'Confirmação de e-mail pendente',
            textAlign: TextAlign.center,
            style: AppType.headline.copyWith(color: tk.text),
          ),
        ),
        if (cleanEmail.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s16),
          _IdentityCredentialCard(
            glyph: AccountTileGlyph.mailEnvelope,
            overline: 'E-MAIL PENDENTE',
            value: cleanEmail,
            accentColor: tk.warningInk,
            softFillColor: tk.warningSoft,
          ),
        ],
        const SizedBox(height: AppSpace.s16),
        Text(
          'Você já iniciou seu cadastro com este e-mail, mas falta confirmar o código de 6 dígitos enviado para sua caixa de entrada.',
          textAlign: TextAlign.center,
          style: AppType.bodySm.copyWith(color: tk.textMuted),
        ),
        const SizedBox(height: AppSpace.s24),
        AppButton(
          key: const Key('btn-pending-resend-and-verify'),
          label: 'Enviar novo código e confirmar agora',
          icon: Icons.mark_email_read_rounded,
          onPressed: () {
            if (onResendAndVerify != null) {
              onResendAndVerify!();
            } else {
              Navigator.of(context).maybePop(
                PendingVerificationSheetAction.resendAndVerify,
              );
            }
          },
        ),
        const SizedBox(height: AppSpace.s8),
        AppButton(
          key: const Key('btn-pending-verification-back'),
          label: 'Voltar',
          icon: Icons.arrow_back_rounded,
          variant: AppButtonVariant.tertiary,
          onPressed: () {
            if (onBack != null) {
              onBack!();
            } else {
              Navigator.of(
                context,
              ).maybePop(PendingVerificationSheetAction.back);
            }
          },
        ),
      ],
    );
  }
}

/// Bottom-sheet exibido quando um usuário autenticado com um novo e-mail
/// informa um CPF que já pertence a uma conta existente na plataforma.
class ExistingCpfAccountSheet extends StatelessWidget {
  const ExistingCpfAccountSheet({
    super.key = const Key('existing-cpf-account-sheet'),
    this.cpfMasked,
    this.onSignOutAndGoLogin,
    this.onReviewDigits,
  });

  final String? cpfMasked;
  final VoidCallback? onSignOutAndGoLogin;
  final VoidCallback? onReviewDigits;

  static Future<ExistingCpfSheetAction?> show(
    BuildContext context, {
    String? cpfMasked,
    VoidCallback? onSignOutAndGoLogin,
    VoidCallback? onReviewDigits,
  }) {
    return AppSheet.show<ExistingCpfSheetAction>(
      context,
      builder: (_) => ExistingCpfAccountSheet(
        cpfMasked: cpfMasked,
        onSignOutAndGoLogin: onSignOutAndGoLogin,
        onReviewDigits: onReviewDigits,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final cleanCpf = cpfMasked?.trim() ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.s4),
        const Center(
          child: AccountSheetHeroEmblem(
            kind: AccountEmblemKind.cpfVault,
          ),
        ),
        const SizedBox(height: AppSpace.s12),
        _ProtectionKickerChip(
          label: 'Conta protegida',
          icon: Icons.verified_user_rounded,
          background: tk.successSoft,
          foreground: tk.successInk,
        ),
        const SizedBox(height: AppSpace.s12),
        Semantics(
          header: true,
          child: Text(
            'CPF já vinculado a uma conta existente',
            textAlign: TextAlign.center,
            style: AppType.headline.copyWith(color: tk.text),
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Text(
          'Este CPF já possui cadastro ativo no Desperrengue.',
          textAlign: TextAlign.center,
          style: AppType.bodySm.copyWith(color: tk.textMuted),
        ),
        if (cleanCpf.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s16),
          _IdentityCredentialCard(
            key: const Key('cpf-conflict-credential-card'),
            glyph: AccountTileGlyph.cpfDocument,
            overline: 'DOCUMENTO IDENTIFICADO',
            value: 'CPF: $cleanCpf',
            accentColor: tk.accentInk,
            softFillColor: tk.accentSoft,
            tabular: true,
            showVerifiedBadge: true,
          ),
        ],
        const SizedBox(height: AppSpace.s12),
        AppCard(
          key: const Key('cpf-conflict-security-highlights'),
          variant: AppCardVariant.tonal,
          color: tk.surface,
          borderColor: tk.border,
          radius: 18,
          padding: const EdgeInsets.all(AppSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SecurityFeatureRow(
                glyph: AccountTileGlyph.shieldLock,
                accentColor: tk.accentInk,
                softFillColor: tk.accentSoft,
                title: 'Proteção antifraude',
                description:
                    'Mantemos um único cadastro por CPF para proteger seus dados.',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s12),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: tk.border.withValues(alpha: 0.7),
                ),
              ),
              _SecurityFeatureRow(
                glyph: AccountTileGlyph.dualProfiles,
                accentColor: tk.successInk,
                softFillColor: tk.successSoft,
                title: 'Cliente e Profissional juntos',
                description:
                    'A mesma conta libera os dois modos sem criar novo cadastro.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s20),
        AppButton(
          key: const Key('btn-cpf-conflict-go-login'),
          label: 'Entrar na conta principal',
          icon: Icons.login_rounded,
          trailingArrow: true,
          onPressed: () {
            if (onSignOutAndGoLogin != null) {
              onSignOutAndGoLogin!();
            } else {
              Navigator.of(
                context,
              ).maybePop(ExistingCpfSheetAction.signOutAndGoLogin);
            }
          },
        ),
        const SizedBox(height: AppSpace.s12),
        AppButton(
          key: const Key('btn-cpf-conflict-review-digits'),
          label: 'Conferir dígitos do CPF',
          icon: Icons.pin_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: () {
            if (onReviewDigits != null) {
              onReviewDigits!();
            } else {
              Navigator.of(
                context,
              ).maybePop(ExistingCpfSheetAction.reviewCpfDigits);
            }
          },
        ),
        const SizedBox(height: AppSpace.s4),
      ],
    );
  }
}
