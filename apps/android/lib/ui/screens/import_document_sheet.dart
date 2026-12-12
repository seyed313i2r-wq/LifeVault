// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar/jalali_calendar.dart';
import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/vault_widgets.dart';

class ImportDocumentSheet extends ConsumerStatefulWidget {
  const ImportDocumentSheet({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  ConsumerState<ImportDocumentSheet> createState() =>
      _ImportDocumentSheetState();
}

class _ImportDocumentSheetState extends ConsumerState<ImportDocumentSheet> {
  final _titleController = TextEditingController();
  final _ownerController = TextEditingController();
  final _refController = TextEditingController();
  final _tagsController = TextEditingController();
  final _notesController = TextEditingController();

  late String _categoryId;
  late CalendarOrigin _dateCalendar;
  CalendarDateValue? _expiryDate;
  bool _isPinned = false;
  bool _isSaving = false;
  String? _titleError;

  String? _pickedFilename;
  String? _pickedMimeType;
  Uint8List? _pickedBytes;

  @override
  void initState() {
    super.initState();
    final vaultState = ref.read(vaultControllerProvider);
    final categories =
        vaultState.snapshot?.categories ?? CategoryRecord.defaultCategories();
    _categoryId = widget.initialCategoryId ?? categories.first.categoryId;
    _dateCalendar = vaultState.defaultCalendar;
    _ownerController.text = vaultState.isPersian ? 'خودم' : 'Self';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ownerController.dispose();
    _refController.dispose();
    _tagsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.first;
    Uint8List? bytes = picked.bytes;
    if (bytes == null && picked.path != null) {
      bytes = await File(picked.path!).readAsBytes();
    }
    if (bytes == null) return;
    final ext = (picked.extension ?? '').toLowerCase();
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    setState(() {
      _pickedFilename = picked.name;
      _pickedMimeType = mime;
      _pickedBytes = bytes;
      if (_titleController.text.trim().isEmpty) {
        final dot = picked.name.lastIndexOf('.');
        _titleController.text = dot > 0
            ? picked.name.substring(0, dot)
            : picked.name;
      }
    });
  }

  Future<void> _pickExpiryDate() async {
    if (_dateCalendar == CalendarOrigin.jalali) {
      final picked = await showDialog<DateTime>(
        context: context,
        animationStyle: vaultOverlayAnimationStyle,
        builder: (ctx) => _JalaliDatePickerDialog(
          initialDate:
              _expiryDate?.toDateTime() ??
              DateTime.now().add(const Duration(days: 365)),
          isPersian: ref.read(vaultControllerProvider).isPersian,
        ),
      );
      if (picked != null) {
        setState(() {
          _expiryDate = CalendarDateValue.fromDateTime(
            picked,
            origin: CalendarOrigin.jalali,
          );
        });
      }
    } else {
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate:
            _expiryDate?.toDateTime() ?? now.add(const Duration(days: 365)),
        firstDate: DateTime(1920),
        lastDate: DateTime(2150),
      );
      if (picked != null) {
        setState(() {
          _expiryDate = CalendarDateValue.fromDateTime(
            picked,
            origin: CalendarOrigin.gregorian,
          );
        });
      }
    }
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (_titleController.text.trim().isEmpty) {
      setState(() => _titleError = l10n.fieldTitleRequired);
      return;
    }
    setState(() {
      _titleError = null;
      _isSaving = true;
    });

    final tags = _tagsController.text
        .split(RegExp(r'[,،]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    await ref
        .read(vaultControllerProvider.notifier)
        .addDocument(
          title: _titleController.text,
          categoryId: _categoryId,
          ownerLabel: _ownerController.text,
          referenceNumber: _refController.text,
          expiryDate: _expiryDate,
          tags: tags,
          notes: _notesController.text,
          isPinned: _isPinned,
          attachmentFilename: _pickedFilename,
          attachmentMimeType: _pickedMimeType,
          attachmentPlainBytes: _pickedBytes,
        );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vaultState = ref.watch(vaultControllerProvider);
    final categories =
        vaultState.snapshot?.categories ?? CategoryRecord.defaultCategories();
    final semantic = context.vaultColors;
    final scheme = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.96,
      minChildSize: 0.55,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: semantic.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.importSheetTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickFile,
                      icon: const Icon(Icons.upload_file_rounded),
                      label: Text(l10n.importPickFileButton),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _pickedFilename != null && _pickedBytes != null
                          ? l10n.importFileSelected(
                              _pickedFilename!,
                              formatBytesLabel(_pickedBytes!.length),
                            )
                          : l10n.importNoFileSelected,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _pickedFilename != null
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: _pickedFilename != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _titleController,
                      enabled: !_isSaving,
                      decoration: InputDecoration(
                        labelText: l10n.fieldTitle,
                        errorText: _titleError,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _categoryId,
                      decoration: InputDecoration(
                        labelText: l10n.fieldCategory,
                      ),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.categoryId,
                              child: Text(
                                c.localizedName(
                                  isPersian: vaultState.isPersian,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _isSaving
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() => _categoryId = val);
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ownerController,
                            enabled: !_isSaving,
                            decoration: InputDecoration(
                              labelText: l10n.fieldOwner,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(
                              controller: _refController,
                              enabled: !_isSaving,
                              decoration: InputDecoration(
                                labelText: l10n.fieldReferenceNumber,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n.fieldExpiryDate,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                SegmentedButton<CalendarOrigin>(
                                  segments: [
                                    ButtonSegment(
                                      value: CalendarOrigin.jalali,
                                      label: Text(
                                        vaultState.isPersian
                                            ? 'شمسی'
                                            : 'Jalali',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    ButtonSegment(
                                      value: CalendarOrigin.gregorian,
                                      label: Text(
                                        vaultState.isPersian
                                            ? 'میلادی'
                                            : 'Greg.',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                  selected: {_dateCalendar},
                                  onSelectionChanged: (s) {
                                    setState(() {
                                      _dateCalendar = s.first;
                                      if (_expiryDate != null) {
                                        _expiryDate = CalendarDateValue(
                                          isoDate: _expiryDate!.isoDate,
                                          calendarOrigin: _dateCalendar,
                                        );
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _expiryDate == null
                                        ? l10n.fieldNoExpiry
                                        : JalaliCalendar.formatForLocale(
                                            _expiryDate!,
                                            displayCalendar: _dateCalendar,
                                            isPersianLocale:
                                                vaultState.isPersian,
                                          ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: _expiryDate != null
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                  ),
                                ),
                                if (_expiryDate != null)
                                  TextButton(
                                    onPressed: _isSaving
                                        ? null
                                        : () => setState(
                                            () => _expiryDate = null,
                                          ),
                                    child: Text(l10n.fieldClearExpiry),
                                  ),
                                FilledButton.tonal(
                                  onPressed: _isSaving ? null : _pickExpiryDate,
                                  child: Text(l10n.fieldPickExpiry),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _tagsController,
                      enabled: !_isSaving,
                      decoration: InputDecoration(labelText: l10n.fieldTags),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _notesController,
                      enabled: !_isSaving,
                      maxLines: 3,
                      decoration: InputDecoration(labelText: l10n.fieldNotes),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      value: _isPinned,
                      onChanged: _isSaving
                          ? null
                          : (v) => setState(() => _isPinned = v),
                      title: Text(l10n.fieldPinDocument),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _isSaving ? null : () => _save(l10n),
                      child: _isSaving
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    l10n.savingDocumentStatus,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            )
                          : Text(l10n.saveDocumentButton),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _JalaliDatePickerDialog extends StatefulWidget {
  const _JalaliDatePickerDialog({
    required this.initialDate,
    required this.isPersian,
  });

  final DateTime initialDate;
  final bool isPersian;

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late int _year;
  late int _month;
  late int _day;

  @override
  void initState() {
    super.initState();
    final j = JalaliCalendar.fromDateTime(widget.initialDate);
    _year = j.year;
    _month = j.month;
    _day = j.day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final maxDays = JalaliCalendar.daysInJalaliMonth(_year, _month);
    if (_day > maxDays) _day = maxDays;
    final months = widget.isPersian
        ? JalaliCalendar.persianMonthNames
        : JalaliCalendar.englishJalaliMonthNames;

    return AlertDialog(
      title: Text(l10n.calendarJalali),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _month,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: widget.isPersian ? 'ماه' : 'Month',
            ),
            items: List.generate(12, (i) => i + 1)
                .map(
                  (m) => DropdownMenuItem(value: m, child: Text(months[m - 1])),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _month = v);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _day,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: widget.isPersian ? 'روز' : 'Day',
                  ),
                  items: List.generate(maxDays, (i) => i + 1)
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(
                            widget.isPersian
                                ? JalaliCalendar.toPersianDigits('$d')
                                : '$d',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _day = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _year,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: widget.isPersian ? 'سال' : 'Year',
                  ),
                  items: List.generate(71, (i) => 1380 + i)
                      .map(
                        (y) => DropdownMenuItem(
                          value: y,
                          child: Text(
                            widget.isPersian
                                ? JalaliCalendar.toPersianDigits('$y')
                                : '$y',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _year = v);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            final dt = JalaliCalendar.toGregorian(_year, _month, _day);
            Navigator.of(context).pop(dt);
          },
          child: Text(l10n.fieldPickExpiry),
        ),
      ],
    );
  }
}
