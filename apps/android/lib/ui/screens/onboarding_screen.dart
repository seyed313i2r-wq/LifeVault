// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar/jalali_calendar.dart';
import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _showCreateForm = false;
  bool _obscurePass = true;
  bool _zeroRecoveryAck = false;
  String? _validationError;

  final _passController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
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

  Future<void> _submitCreate(AppLocalizations l10n) async {
    final pass = _passController.text;
    final confirm = _confirmController.text;
    if (pass.length < 8) {
      setState(() => _validationError = l10n.passphraseTooShort);
      return;
    }
    if (pass != confirm) {
      setState(() => _validationError = l10n.passphraseMismatch);
      return;
    }
    if (!_zeroRecoveryAck) {
      setState(() => _validationError = l10n.zeroRecoveryRequired);
      return;
    }
    setState(() => _validationError = null);
    await ref.read(vaultControllerProvider.notifier).createVault(pass);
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: semantic.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.shield_rounded, color: scheme.primary),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.appTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  QuickControlsBar(
                    isPersian: vaultState.isPersian,
                    themePreference: vaultState.themePreference,
                    onToggleLanguage: () => _toggleLanguage(vaultState),
                    onCycleTheme: () => _cycleTheme(vaultState),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0, 0.03),
                      end: Offset.zero,
                    ).animate(anim);
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: _showCreateForm
                      ? _buildCreateForm(context, l10n, vaultState)
                      : _buildIntro(context, l10n, vaultState),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(
    BuildContext context,
    AppLocalizations l10n,
    AppVaultState vaultState,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.vaultColors;

    return SingleChildScrollView(
      key: const ValueKey('intro'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: semantic.accentSoft,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: semantic.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n.offlineBadge,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.onboardingTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.onboardingSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _FeatureTile(
            icon: Icons.enhanced_encryption_rounded,
            title: l10n.onboardingFeatureCryptoTitle,
            subtitle: l10n.onboardingFeatureCryptoDesc,
          ),
          const SizedBox(height: 10),
          _FeatureTile(
            icon: Icons.calendar_month_rounded,
            title: l10n.onboardingFeatureBilingualTitle,
            subtitle: l10n.onboardingFeatureBilingualDesc,
          ),
          const SizedBox(height: 10),
          _FeatureTile(
            icon: Icons.flight_takeoff_rounded,
            title: l10n.onboardingFeatureOfflineTitle,
            subtitle: l10n.onboardingFeatureOfflineDesc,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.calendarLabel,
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 2),
                      Text(
                        vaultState.defaultCalendar == CalendarOrigin.jalali
                            ? l10n.calendarJalali
                            : l10n.calendarGregorian,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  SegmentedButton<CalendarOrigin>(
                    segments: [
                      ButtonSegment(
                        value: CalendarOrigin.jalali,
                        label: Text(l10n.isJalaliShort,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      ButtonSegment(
                        value: CalendarOrigin.gregorian,
                        label: Text(l10n.isGregorianShort,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    selected: {vaultState.defaultCalendar},
                    onSelectionChanged: (set) {
                      ref
                          .read(vaultControllerProvider.notifier)
                          .setPreUnlockPreferences(defaultCalendar: set.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => setState(() => _showCreateForm = true),
            icon: const Icon(Icons.lock_outline_rounded),
            label: Text(l10n.onboardingGetStarted),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateForm(
    BuildContext context,
    AppLocalizations l10n,
    AppVaultState vaultState,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.vaultColors;

    return SingleChildScrollView(
      key: const ValueKey('create'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: vaultState.isBusy
                    ? null
                    : () => setState(() => _showCreateForm = false),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  l10n.createVaultTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: semantic.warningBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: semantic.warningFg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.createVaultSubtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: semantic.warningFg,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _passController,
            obscureText: _obscurePass,
            enabled: !vaultState.isBusy,
            decoration: InputDecoration(
              labelText: l10n.passphraseLabel,
              hintText: l10n.passphraseHint,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscurePass = !_obscurePass),
                icon: Icon(_obscurePass
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _confirmController,
            obscureText: _obscurePass,
            enabled: !vaultState.isBusy,
            decoration: InputDecoration(
              labelText: l10n.passphraseConfirmLabel,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: CheckboxListTile(
              value: _zeroRecoveryAck,
              onChanged: vaultState.isBusy
                  ? null
                  : (v) => setState(() => _zeroRecoveryAck = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                l10n.zeroRecoveryAck,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          if (_validationError != null) ...[
            const SizedBox(height: 12),
            Text(
              _validationError!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.error, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: vaultState.isBusy ? null : () => _submitCreate(l10n),
            child: vaultState.isBusy
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          l10n.creatingVaultStatus,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Text(l10n.createVaultButton),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final semantic = context.vaultColors;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: semantic.subtleSurface,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: scheme.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on AppLocalizations {
  String get isJalaliShort => localeName == 'fa' ? 'شمسی' : 'Jalali';
  String get isGregorianShort => localeName == 'fa' ? 'میلادی' : 'Greg.';
}
