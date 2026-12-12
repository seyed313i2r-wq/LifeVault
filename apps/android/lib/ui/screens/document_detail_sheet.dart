// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar/jalali_calendar.dart';
import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';

class DocumentDetailSheet extends ConsumerStatefulWidget {
  const DocumentDetailSheet({super.key, required this.docId});

  final String docId;

  @override
  ConsumerState<DocumentDetailSheet> createState() =>
      _DocumentDetailSheetState();
}

class _DocumentDetailSheetState extends ConsumerState<DocumentDetailSheet> {
  String? _verificationMessage;
  bool _verifying = false;

  Future<void> _verifyBlob(
    AttachmentSummary attachment,
    AppLocalizations l10n,
  ) async {
    setState(() => _verifying = true);
    try {
      final bytes = await ref
          .read(vaultControllerProvider.notifier)
          .decryptAttachmentForVerification(attachment);
      if (bytes != null && mounted) {
        setState(() {
          _verificationMessage = l10n.detailIntegrityOk(bytes.length);
        });
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _confirmDelete(AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: vaultOverlayAnimationStyle,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.detailDeleteConfirmTitle),
        content: Text(l10n.detailDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref
          .read(vaultControllerProvider.notifier)
          .deleteDocument(widget.docId);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final snapshot = vaultState.snapshot;
    final doc = snapshot?.documents
        .where((d) => d.docId == widget.docId)
        .firstOrNull;
    if (snapshot == null || doc == null) {
      return const SizedBox.shrink();
    }

    final category = snapshot.categories.firstWhere(
      (c) => c.categoryId == doc.categoryId,
      orElse: () => snapshot.categories.last,
    );
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.vaultColors;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: semantic.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: semantic.accentSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      categoryIconFor(category.iconKey),
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${category.localizedName(isPersian: vaultState.isPersian)} • ${doc.ownerLabel}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => ref
                        .read(vaultControllerProvider.notifier)
                        .togglePin(doc.docId),
                    icon: Icon(
                      doc.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      color: doc.isPinned
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (doc.referenceNumber != null) ...[
                Text(
                  l10n.fieldReferenceNumber,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ReferenceCodePill(code: doc.referenceNumber!),
                ),
                const SizedBox(height: 16),
              ],
              if (doc.expiryDate != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.fieldExpiryDate,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${JalaliCalendar.formatForLocale(doc.expiryDate!, displayCalendar: CalendarOrigin.jalali, isPersianLocale: vaultState.isPersian)}  •  ${JalaliCalendar.formatForLocale(doc.expiryDate!, displayCalendar: CalendarOrigin.gregorian, isPersianLocale: vaultState.isPersian)}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (doc.tags.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: doc.tags
                      .map(
                        (t) => Chip(
                          label: Text(t),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 14),
              ],
              if (doc.notes.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.fieldNotes,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(doc.notes),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (doc.attachments.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.detailAttachmentLabel,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 8),
                        ...doc.attachments.map(
                          (att) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    att.isPdf
                                        ? Icons.picture_as_pdf_rounded
                                        : Icons.insert_drive_file_rounded,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${att.originalFilename} (${formatBytesLabel(att.byteSizePlaintext)})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _verifying
                                    ? null
                                    : () => _verifyBlob(att, l10n),
                                icon: const Icon(Icons.verified_user_rounded),
                                label: Text(l10n.detailVerifyIntegrity),
                              ),
                              if (_verificationMessage != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _verificationMessage!,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: semantic.successFg,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                onPressed: () => _confirmDelete(l10n),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.detailDeleteDocument),
              ),
            ],
          ),
        );
      },
    );
  }
}
