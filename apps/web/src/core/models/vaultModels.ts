// SPDX-License-Identifier: GPL-3.0-or-later

import { CalendarDateValue, CalendarOrigin } from '../calendar/jalaliCalendar';
import { tokenizeForIndex } from '../normalization/persianNormalizer';

export type LanguageCode = 'fa-IR' | 'en-US';
export type ThemePreference = 'system' | 'light' | 'dark';

export interface VaultMetadata {
  vault_id: string;
  display_name: string;
  preferred_language: LanguageCode;
  default_calendar: CalendarOrigin;
  theme_preference: ThemePreference;
  numeral_preference: 'locale';
  created_at: string;
  updated_at: string;
}

export interface CategoryRecord {
  category_id: string;
  slug: string;
  name_en: string;
  name_fa: string;
  icon_key: string;
  is_builtin: boolean;
  sort_order: number;
}

export interface AttachmentSummary {
  attachment_id: string;
  kind: 'pdf' | 'image_set';
  blob_id: string;
  original_filename: string;
  mime_type: string;
  byte_size_plaintext: number;
  sha256_plaintext: string;
  created_at: string;
}

export interface DocumentRecord {
  doc_id: string;
  title: string;
  category_id: string;
  owner_label: string;
  tags: string[];
  reference_number: string | null;
  issue_date: CalendarDateValue | null;
  expiry_date: CalendarDateValue | null;
  reminder_days: number[];
  notes: string;
  extracted_text: string | null;
  is_pinned: boolean;
  is_archived: boolean;
  attachments: AttachmentSummary[];
  revision: number;
  created_at: string;
  updated_at: string;
}

export interface VaultSnapshot {
  schema_version: 1;
  vault: VaultMetadata;
  categories: CategoryRecord[];
  documents: DocumentRecord[];
}

export function defaultCategories(): CategoryRecord[] {
  return [
    {
      category_id: '10000000-0000-4000-8000-000000000001',
      slug: 'identity',
      name_en: 'Identity & Civil',
      name_fa: 'هویتی و سجلی',
      icon_key: 'badge',
      is_builtin: true,
      sort_order: 0,
    },
    {
      category_id: '10000000-0000-4000-8000-000000000002',
      slug: 'health',
      name_en: 'Health & Medical',
      name_fa: 'سلامت و درمان',
      icon_key: 'medical',
      is_builtin: true,
      sort_order: 1,
    },
    {
      category_id: '10000000-0000-4000-8000-000000000003',
      slug: 'finance',
      name_en: 'Finance & Tax',
      name_fa: 'مالی و بانکی',
      icon_key: 'finance',
      is_builtin: true,
      sort_order: 2,
    },
    {
      category_id: '10000000-0000-4000-8000-000000000004',
      slug: 'housing',
      name_en: 'Housing & Property',
      name_fa: 'مسکن و املاک',
      icon_key: 'home',
      is_builtin: true,
      sort_order: 3,
    },
    {
      category_id: '10000000-0000-4000-8000-000000000005',
      slug: 'vehicles',
      name_en: 'Vehicles',
      name_fa: 'خودرو',
      icon_key: 'car',
      is_builtin: true,
      sort_order: 4,
    },
    {
      category_id: '10000000-0000-4000-8000-000000000006',
      slug: 'work',
      name_en: 'Education & Work',
      name_fa: 'آموزش و کار',
      icon_key: 'work',
      is_builtin: true,
      sort_order: 5,
    },
    {
      category_id: '10000000-0000-4000-8000-000000000007',
      slug: 'other',
      name_en: 'Other Records',
      name_fa: 'سایر اسناد',
      icon_key: 'folder',
      is_builtin: true,
      sort_order: 6,
    },
  ];
}

export function buildDocumentSearchTokens(doc: DocumentRecord): string[] {
  const combined = [
    doc.title,
    doc.owner_label,
    doc.reference_number ?? '',
    doc.tags.join(' '),
    doc.notes,
    doc.extracted_text ?? '',
  ].join(' ');
  return tokenizeForIndex(combined);
}
