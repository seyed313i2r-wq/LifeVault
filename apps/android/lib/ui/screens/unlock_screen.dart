// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar/jalali_calendar.dart';
import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _passController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passController.dispose();
    super.dispose();
  }

  void _toggleLanguage(AppVaultState state) {
    final nextLang = state.isPersian ? 'en-US' : 'fa-IR';
    final nextCal = nextLang == 'fa-IR' ? CalendarOrigin.jalali : CalendarOrigin.gregorian;
    ref.read(vaultControllerProvider.notifier).setPreUnlockPreferences(
          preferredLanguage: nextLang,
          defaultCalendar: nextCal,
        );
  }

  void _cycleTheme(AppVaultState state) {
    final next = switch (state.themePreference) {
      AppThemePreference.system => AppThemePreference.light,
      AppThemePreference.light => AppThemePreference.dark,
      AppThemePreference.dark => AppThemePreference.system,
    };
    ref.read(vaultControllerProvider.notifier).setPreUnlockPreferences(
          themePreference: next,
        );
  }

  Future<void> _unlock() async {
    await ref
        .read(vaultControllerProvider.notifier)
        .unlockWithPassphrase(_passController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.vaultColors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: QuickControlsBar(
                  isPersian: vaultState.isPersian,
                  themePreference: vaultState.themePreference,
                  onToggleLanguage: () => _toggleLanguage(vaultState),
                  onCycleTheme: () => _cycleTheme(vaultState),
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: semantic.accentSoft,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: semantic.cardBorder),
                              ),
                              child: Icon(
                                Icons.lock_rounded,
                                size: 34,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            l10n.unlockTitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.unlockSubtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _passController,
                            obscureText: _obscure,
                            enabled: !vaultState.isBusy,
                            onSubmitted: (_) => _unlock(),
                            decoration: InputDecoration(
                              labelText: l10n.passphraseLabel,
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(_obscure
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded),
                              ),
                            ),
                          ),
                          if (vaultState.errorKey == 'wrong_passphrase') ...[
                            const SizedBox(height: 10),
                            Text(
                              l10n.unlockWrongPassphrase,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: scheme.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: vaultState.isBusy ? null : _unlock,
                            child: vaultState.isBusy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : Text(l10n.unlockButton),
                          ),
                          if (vaultState.biometricAvailable) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: vaultState.isBusy
                                  ? null
                                  : () => ref
                                      .read(vaultControllerProvider.notifier)
                                      .unlockWithBiometrics(l10n.unlockBiometricButton),
                              icon: const Icon(Icons.fingerprint_rounded),
                              label: Text(l10n.unlockBiometricButton),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.biometricConvenienceNote,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ],
                      ),
                    ),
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
