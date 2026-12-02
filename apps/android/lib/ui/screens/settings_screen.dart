// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar/jalali_calendar.dart';
import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final controller = ref.read(vaultControllerProvider.notifier);
    final header = vaultState.header;
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.vaultColors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 116),
      children: [
        Text(
          l10n.settingsSectionPreferences,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.languageLabel,
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'fa-IR',
                        label: Text(l10n.languagePersian,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      ButtonSegment(
                        value: 'en-US',
                        label: Text(l10n.languageEnglish,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    selected: {vaultState.preferredLanguage},
                    onSelectionChanged: (set) {
                      final lang = set.first;
                      controller.setPreUnlockPreferences(
                        preferredLanguage: lang,
                        defaultCalendar: lang == 'fa-IR'
                            ? CalendarOrigin.jalali
                            : CalendarOrigin.gregorian,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Text(l10n.calendarLabel,
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<CalendarOrigin>(
                    segments: [
                      ButtonSegment(
                        value: CalendarOrigin.jalali,
                        label: Text(l10n.calendarJalali,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      ButtonSegment(
                        value: CalendarOrigin.gregorian,
                        label: Text(l10n.calendarGregorian,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    selected: {vaultState.defaultCalendar},
                    onSelectionChanged: (set) {
                      controller.setPreUnlockPreferences(
                        defaultCalendar: set.first,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Text(l10n.themeLabel,
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AppThemePreference>(
                    segments: [
                      ButtonSegment(
                        value: AppThemePreference.system,
                        label: Text(l10n.themeSystem,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      ButtonSegment(
                        value: AppThemePreference.light,
                        label: Text(l10n.themeLight,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      ButtonSegment(
                        value: AppThemePreference.dark,
                        label: Text(l10n.themeDark,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    selected: {vaultState.themePreference},
                    onSelectionChanged: (set) {
                      controller.setPreUnlockPreferences(
                        themePreference: set.first,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.settingsSectionSecurity,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                value: vaultState.flagSecureEnabled,
                onChanged: controller.toggleFlagSecure,
                title: Text(l10n.settingsFlagSecure),
                subtitle: Text(
                  l10n.settingsFlagSecureDesc,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: vaultState.biometricEnabled,
                onChanged: vaultState.biometricAvailable
                    ? controller.toggleBiometricUnlock
                    : null,
                title: Text(l10n.settingsBiometricToggle),
                subtitle: Text(
                  vaultState.biometricAvailable
                      ? l10n.biometricConvenienceNote
                      : l10n.settingsBiometricUnavailable,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.lock_rounded, color: scheme.primary),
                title: Text(l10n.settingsLockNow),
                onTap: controller.lockVault,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.settingsSectionVaultInfo,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (header != null) ...[
                  Text(
                    l10n.settingsCryptoSummary(
                      header.passphraseSlot.kdfParams.memoryKiB,
                      header.passphraseSlot.kdfParams.iterations,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 6),
                ],
                Row(
                  children: [
                    Icon(Icons.shield_outlined,
                        size: 16, color: semantic.successFg),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.settingsOfflineSummary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
