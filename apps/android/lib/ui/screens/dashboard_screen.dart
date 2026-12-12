// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';
import 'document_detail_sheet.dart';
import 'import_document_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _openImport(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: vaultOverlayAnimationStyle,
      builder: (_) => const ImportDocumentSheet(),
    );
  }

  void _openDetail(BuildContext context, String docId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: vaultOverlayAnimationStyle,
      builder: (_) => DocumentDetailSheet(docId: docId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final snapshot = vaultState.snapshot;
    if (snapshot == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final semantic = context.vaultColors;
    final activeDocs = snapshot.documents.where((d) => !d.isArchived).toList();
    final pinnedDocs = activeDocs.where((d) => d.isPinned).toList();
    final expiringDocs =
        activeDocs.where((d) {
          final days = d.daysUntilExpiry();
          return days != null && days <= 60;
        }).toList()..sort(
          (a, b) => (a.daysUntilExpiry() ?? 9999).compareTo(
            b.daysUntilExpiry() ?? 9999,
          ),
        );

    CategoryRecord categoryFor(String id) => snapshot.categories.firstWhere(
      (c) => c.categoryId == id,
      orElse: () => snapshot.categories.last,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 116),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: semantic.accentSoft,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: semantic.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            size: 14,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.offlineBadge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () =>
                        ref.read(vaultControllerProvider.notifier).lockVault(),
                    tooltip: l10n.settingsLockNow,
                    icon: const Icon(Icons.lock_outline_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.dashboardGreeting,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.dashboardProtectedCount(activeDocs.length),
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openImport(context),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.dashboardQuickImport),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (activeDocs.isEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Icon(
                    Icons.folder_copy_outlined,
                    size: 44,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.dashboardEmptyTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.dashboardEmptySubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => ref
                        .read(vaultControllerProvider.notifier)
                        .addSampleBilingualRecords(),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(l10n.loadDemoSampleAction),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          Text(
            l10n.dashboardExpiringSoon,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (expiringDocs.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: semantic.successFg,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.dashboardNoExpiring,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...expiringDocs
                .take(3)
                .map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DocumentCard(
                      document: doc,
                      category: categoryFor(doc.categoryId),
                      displayCalendar: vaultState.defaultCalendar,
                      isPersian: vaultState.isPersian,
                      onTap: () => _openDetail(context, doc.docId),
                      onTogglePin: () => ref
                          .read(vaultControllerProvider.notifier)
                          .togglePin(doc.docId),
                    ),
                  ),
                ),
          if (pinnedDocs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              l10n.dashboardPinnedDocs,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            ...pinnedDocs.map(
              (doc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DocumentCard(
                  document: doc,
                  category: categoryFor(doc.categoryId),
                  displayCalendar: vaultState.defaultCalendar,
                  isPersian: vaultState.isPersian,
                  onTap: () => _openDetail(context, doc.docId),
                  onTogglePin: () => ref
                      .read(vaultControllerProvider.notifier)
                      .togglePin(doc.docId),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.dashboardRecentDocs,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...activeDocs
              .take(5)
              .map(
                (doc) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: DocumentCard(
                    document: doc,
                    category: categoryFor(doc.categoryId),
                    displayCalendar: vaultState.defaultCalendar,
                    isPersian: vaultState.isPersian,
                    onTap: () => _openDetail(context, doc.docId),
                    onTogglePin: () => ref
                        .read(vaultControllerProvider.notifier)
                        .togglePin(doc.docId),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}
