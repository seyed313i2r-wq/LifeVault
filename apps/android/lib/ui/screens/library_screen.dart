// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';
import 'document_detail_sheet.dart';

enum LibraryFilterMode { all, pinned, expiring, archived }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({
    super.key,
    this.selectedCategoryId,
    this.onClearCategory,
  });

  final String? selectedCategoryId;
  final VoidCallback? onClearCategory;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _searchController = TextEditingController();
  LibraryFilterMode _filter = LibraryFilterMode.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final snapshot = vaultState.snapshot;
    if (snapshot == null) return const SizedBox.shrink();

    final controller = ref.read(vaultControllerProvider.notifier);
    final results = controller.searchDocuments(
      query: _searchController.text,
      categoryId: widget.selectedCategoryId,
      pinnedOnly: _filter == LibraryFilterMode.pinned,
      expiringOnly: _filter == LibraryFilterMode.expiring,
      archivedOnly: _filter == LibraryFilterMode.archived,
    );

    CategoryRecord categoryFor(String id) => snapshot.categories.firstWhere(
      (c) => c.categoryId == id,
      orElse: () => snapshot.categories.last,
    );

    final selectedCat = widget.selectedCategoryId == null
        ? null
        : categoryFor(widget.selectedCategoryId!);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.librarySearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (selectedCat != null) ...[
                      InputChip(
                        selected: true,
                        label: Text(
                          selectedCat.localizedName(
                            isPersian: vaultState.isPersian,
                          ),
                        ),
                        onDeleted: widget.onClearCategory,
                      ),
                      const SizedBox(width: 8),
                    ],
                    ChoiceChip(
                      label: Text(l10n.libraryFilterAll),
                      selected: _filter == LibraryFilterMode.all,
                      onSelected: (_) =>
                          setState(() => _filter = LibraryFilterMode.all),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.libraryFilterPinned),
                      selected: _filter == LibraryFilterMode.pinned,
                      onSelected: (_) =>
                          setState(() => _filter = LibraryFilterMode.pinned),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.libraryFilterExpiring),
                      selected: _filter == LibraryFilterMode.expiring,
                      onSelected: (_) =>
                          setState(() => _filter = LibraryFilterMode.expiring),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.libraryFilterArchived),
                      selected: _filter == LibraryFilterMode.archived,
                      onSelected: (_) =>
                          setState(() => _filter = LibraryFilterMode.archived),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.libraryEmptyResults,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 116),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final doc = results[index];
                    return DocumentCard(
                      document: doc,
                      category: categoryFor(doc.categoryId),
                      displayCalendar: vaultState.defaultCalendar,
                      isPersian: vaultState.isPersian,
                      onTap: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          sheetAnimationStyle: vaultOverlayAnimationStyle,
                          builder: (_) => DocumentDetailSheet(docId: doc.docId),
                        );
                      },
                      onTogglePin: () => controller.togglePin(doc.docId),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
