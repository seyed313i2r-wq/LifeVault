// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import '../calendar/jalali_calendar.dart';
import '../normalization/persian_normalizer.dart';

enum AppThemePreference {
  system,
  light,
  dark;

  ThemeMode toThemeMode() => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  static AppThemePreference fromJson(String? value) => switch (value) {
        'light' => AppThemePreference.light,
        'dark' => AppThemePreference.dark,
        _ => AppThemePreference.system,
      };
}

@immutable
class VaultMetadata {
  const VaultMetadata({
    required this.vaultId,
    required this.displayName,
    required this.preferredLanguage,
    required this.defaultCalendar,
    required this.themePreference,
    required this.flagSecureEnabled,
    required this.biometricEnabled,
    required this.createdAt,
    required this.updatedAt,
  });

  final String vaultId;
  final String displayName;
  final String preferredLanguage; // 'fa-IR' | 'en-US'
  final CalendarOrigin defaultCalendar;
  final AppThemePreference themePreference;
  final bool flagSecureEnabled;
  final bool biometricEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPersian => preferredLanguage == 'fa-IR';

  VaultMetadata copyWith({
    String? displayName,
    String? preferredLanguage,
    CalendarOrigin? defaultCalendar,
    AppThemePreference? themePreference,
    bool? flagSecureEnabled,
    bool? biometricEnabled,
    DateTime? updatedAt,
  }) =>
      VaultMetadata(
        vaultId: vaultId,
        displayName: displayName ?? this.displayName,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        defaultCalendar: defaultCalendar ?? this.defaultCalendar,
        themePreference: themePreference ?? this.themePreference,
        flagSecureEnabled: flagSecureEnabled ?? this.flagSecureEnabled,
        biometricEnabled: biometricEnabled ?? this.biometricEnabled,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'vault_id': vaultId,
        'display_name': displayName,
        'preferred_language': preferredLanguage,
        'default_calendar': defaultCalendar.toJson(),
        'theme_preference': themePreference.name,
        'flag_secure_enabled': flagSecureEnabled,
        'biometric_enabled': biometricEnabled,
        'numeral_preference': 'locale',
        'created_at': createdAt.toUtc().toIso8601String(),
        'updated_at': updatedAt.toUtc().toIso8601String(),
      };

  factory VaultMetadata.fromJson(Map<String, dynamic> json) => VaultMetadata(
        vaultId: json['vault_id'] as String,
        displayName: json['display_name'] as String,
        preferredLanguage: json['preferred_language'] as String,
        defaultCalendar: CalendarOrigin.fromJson(json['default_calendar'] as String),
        themePreference: AppThemePreference.fromJson(json['theme_preference'] as String?),
        flagSecureEnabled: json['flag_secure_enabled'] as bool? ?? true,
        biometricEnabled: json['biometric_enabled'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}

@immutable
class CategoryRecord {
  const CategoryRecord({
    required this.categoryId,
    required this.slug,
    required this.nameEn,
    required this.nameFa,
    required this.iconKey,
    required this.isBuiltin,
    required this.sortOrder,
  });

  final String categoryId;
  final String slug;
  final String nameEn;
  final String nameFa;
  final String iconKey;
  final bool isBuiltin;
  final int sortOrder;

  String localizedName({required bool isPersian}) => isPersian ? nameFa : nameEn;

  Map<String, dynamic> toJson() => {
        'category_id': categoryId,
        'slug': slug,
        'name_en': nameEn,
        'name_fa': nameFa,
        'icon_key': iconKey,
        'is_builtin': isBuiltin,
        'sort_order': sortOrder,
      };

  factory CategoryRecord.fromJson(Map<String, dynamic> json) => CategoryRecord(
        categoryId: json['category_id'] as String,
        slug: json['slug'] as String,
        nameEn: json['name_en'] as String,
        nameFa: json['name_fa'] as String,
        iconKey: json['icon_key'] as String? ?? 'folder',
        isBuiltin: json['is_builtin'] as bool? ?? true,
        sortOrder: json['sort_order'] as int? ?? 0,
      );

  static List<CategoryRecord> defaultCategories() => const [
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000001',
          slug: 'identity',
          nameEn: 'Identity & Civil',
          nameFa: 'هویتی و سجلی',
          iconKey: 'badge',
          isBuiltin: true,
          sortOrder: 0,
        ),
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000002',
          slug: 'health',
          nameEn: 'Health & Medical',
          nameFa: 'سلامت و درمان',
          iconKey: 'medical',
          isBuiltin: true,
          sortOrder: 1,
        ),
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000003',
          slug: 'finance',
          nameEn: 'Finance & Tax',
          nameFa: 'مالی و بانکی',
          iconKey: 'finance',
          isBuiltin: true,
          sortOrder: 2,
        ),
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000004',
          slug: 'housing',
          nameEn: 'Housing & Property',
          nameFa: 'مسکن و املاک',
          iconKey: 'home',
          isBuiltin: true,
          sortOrder: 3,
        ),
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000005',
          slug: 'vehicles',
          nameEn: 'Vehicles',
          nameFa: 'خودرو',
          iconKey: 'car',
          isBuiltin: true,
          sortOrder: 4,
        ),
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000006',
          slug: 'work',
          nameEn: 'Education & Work',
          nameFa: 'آموزش و کار',
          iconKey: 'work',
          isBuiltin: true,
          sortOrder: 5,
        ),
        CategoryRecord(
          categoryId: '10000000-0000-4000-8000-000000000007',
          slug: 'other',
          nameEn: 'Other Records',
          nameFa: 'سایر اسناد',
          iconKey: 'folder',
          isBuiltin: true,
          sortOrder: 6,
        ),
      ];
}

@immutable
class AttachmentSummary {
  const AttachmentSummary({
    required this.attachmentId,
    required this.kind,
    required this.blobId,
    required this.originalFilename,
    required this.mimeType,
    required this.byteSizePlaintext,
    required this.sha256Plaintext,
    required this.createdAt,
  });

  final String attachmentId;
  final String kind; // 'pdf' | 'image_set'
  final String blobId;
  final String originalFilename;
  final String mimeType;
  final int byteSizePlaintext;
  final String sha256Plaintext;
  final DateTime createdAt;

  bool get isPdf => kind == 'pdf';

  Map<String, dynamic> toJson() => {
        'attachment_id': attachmentId,
        'kind': kind,
        'blob_id': blobId,
        'original_filename': originalFilename,
        'mime_type': mimeType,
        'byte_size_plaintext': byteSizePlaintext,
        'sha256_plaintext': sha256Plaintext,
        'created_at': createdAt.toUtc().toIso8601String(),
      };

  factory AttachmentSummary.fromJson(Map<String, dynamic> json) => AttachmentSummary(
        attachmentId: json['attachment_id'] as String,
        kind: json['kind'] as String,
        blobId: json['blob_id'] as String,
        originalFilename: json['original_filename'] as String,
        mimeType: json['mime_type'] as String,
        byteSizePlaintext: json['byte_size_plaintext'] as int,
        sha256Plaintext: json['sha256_plaintext'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

@immutable
class DocumentRecord {
  const DocumentRecord({
    required this.docId,
    required this.title,
    required this.categoryId,
    required this.ownerLabel,
    required this.tags,
    this.referenceNumber,
    this.issueDate,
    this.expiryDate,
    this.reminderDays = const [90, 30, 7],
    this.notes = '',
    this.extractedText,
    this.isPinned = false,
    this.isArchived = false,
    this.attachments = const [],
    this.revision = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  final String docId;
  final String title;
  final String categoryId;
  final String ownerLabel;
  final List<String> tags;
  final String? referenceNumber;
  final CalendarDateValue? issueDate;
  final CalendarDateValue? expiryDate;
  final List<int> reminderDays;
  final String notes;
  final String? extractedText; // Reserved in v1 for PDF text / Phase 4 OCR
  final bool isPinned;
  final bool isArchived;
  final List<AttachmentSummary> attachments;
  final int revision;
  final DateTime createdAt;
  final DateTime updatedAt;

  int? daysUntilExpiry([DateTime? referenceNow]) {
    if (expiryDate == null) return null;
    final now = referenceNow ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = expiryDate!.toDateTime();
    return target.difference(today).inDays;
  }

  List<String> buildSearchTokens() {
    final combined = [
      title,
      ownerLabel,
      referenceNumber ?? '',
      tags.join(' '),
      notes,
      extractedText ?? '',
    ].join(' ');
    return PersianNormalizer.tokenizeForIndex(combined);
  }

  DocumentRecord copyWith({
    String? title,
    String? categoryId,
    String? ownerLabel,
    List<String>? tags,
    String? referenceNumber,
    CalendarDateValue? issueDate,
    CalendarDateValue? expiryDate,
    bool clearExpiryDate = false,
    String? notes,
    String? extractedText,
    bool? isPinned,
    bool? isArchived,
    List<AttachmentSummary>? attachments,
    int? revision,
    DateTime? updatedAt,
  }) =>
      DocumentRecord(
        docId: docId,
        title: title ?? this.title,
        categoryId: categoryId ?? this.categoryId,
        ownerLabel: ownerLabel ?? this.ownerLabel,
        tags: tags ?? this.tags,
        referenceNumber: referenceNumber ?? this.referenceNumber,
        issueDate: issueDate ?? this.issueDate,
        expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
        reminderDays: reminderDays,
        notes: notes ?? this.notes,
        extractedText: extractedText ?? this.extractedText,
        isPinned: isPinned ?? this.isPinned,
        isArchived: isArchived ?? this.isArchived,
        attachments: attachments ?? this.attachments,
        revision: revision ?? this.revision,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'doc_id': docId,
        'title': title,
        'category_id': categoryId,
        'owner_label': ownerLabel,
        'tags': tags,
        'reference_number': referenceNumber,
        'issue_date': issueDate?.toJson(),
        'expiry_date': expiryDate?.toJson(),
        'reminder_days': reminderDays,
        'notes': notes,
        'extracted_text': extractedText,
        'is_pinned': isPinned,
        'is_archived': isArchived,
        'attachments': attachments.map((a) => a.toJson()).toList(),
        'revision': revision,
        'created_at': createdAt.toUtc().toIso8601String(),
        'updated_at': updatedAt.toUtc().toIso8601String(),
      };

  factory DocumentRecord.fromJson(Map<String, dynamic> json) => DocumentRecord(
        docId: json['doc_id'] as String,
        title: json['title'] as String,
        categoryId: json['category_id'] as String,
        ownerLabel: json['owner_label'] as String? ?? 'Self',
        tags: (json['tags'] as List<dynamic>).cast<String>(),
        referenceNumber: json['reference_number'] as String?,
        issueDate: json['issue_date'] == null
            ? null
            : CalendarDateValue.fromJson(json['issue_date'] as Map<String, dynamic>),
        expiryDate: json['expiry_date'] == null
            ? null
            : CalendarDateValue.fromJson(json['expiry_date'] as Map<String, dynamic>),
        reminderDays: (json['reminder_days'] as List<dynamic>?)?.cast<int>() ?? const [90, 30, 7],
        notes: json['notes'] as String? ?? '',
        extractedText: json['extracted_text'] as String?,
        isPinned: json['is_pinned'] as bool? ?? false,
        isArchived: json['is_archived'] as bool? ?? false,
        attachments: (json['attachments'] as List<dynamic>? ?? const [])
            .map((a) => AttachmentSummary.fromJson(a as Map<String, dynamic>))
            .toList(),
        revision: json['revision'] as int? ?? 1,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );
}

class VaultSnapshot {
  VaultSnapshot({
    required this.metadata,
    required this.categories,
    required this.documents,
  });

  final VaultMetadata metadata;
  final List<CategoryRecord> categories;
  final List<DocumentRecord> documents;

  Map<String, dynamic> toJson() => {
        'schema_version': 1,
        'vault': metadata.toJson(),
        'categories': categories.map((c) => c.toJson()).toList(),
        'documents': documents.map((d) => d.toJson()).toList(),
      };

  factory VaultSnapshot.fromJson(Map<String, dynamic> json) => VaultSnapshot(
        metadata: VaultMetadata.fromJson(json['vault'] as Map<String, dynamic>),
        categories: (json['categories'] as List<dynamic>)
            .map((c) => CategoryRecord.fromJson(c as Map<String, dynamic>))
            .toList(),
        documents: (json['documents'] as List<dynamic>)
            .map((d) => DocumentRecord.fromJson(d as Map<String, dynamic>))
            .toList(),
      );
}
