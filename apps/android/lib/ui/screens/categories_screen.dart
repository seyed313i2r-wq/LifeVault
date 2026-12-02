// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key, required this.onSelectCategory});

  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final snapshot = vaultState.snapshot;
    if (snapshot == null) return const SizedBox.shrink();

    final semantic = context.vaultColors;
    final scheme = Theme.of(context).colorScheme;
    final activeDocs =
        snapshot.documents.where((d) => !d.isArchived).toList();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.18,
      ),
      itemCount: snapshot.categories.length,
      itemBuilder: (context, index) {
        final category = snapshot.categories[index];
        final count = activeDocs
            .where((d) => d.categoryId == category.categoryId)
            .length;
        return FadeSlideIn(
          delayMs: index * 25,
          child: ScaleTap(
            onTap: () => onSelectCategory(category.categoryId),
            child: Card(
              child: InkWell(
                onTap: () => onSelectCategory(category.categoryId),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: semantic.accentSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          categoryIconFor(category.iconKey),
                          color: scheme.primary,
                          size: 22,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.localizedName(
                                isPersian: vaultState.isPersian),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.categoriesDocCount(count),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
