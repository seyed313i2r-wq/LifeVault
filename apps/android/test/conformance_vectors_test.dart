// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifevault/core/calendar/jalali_calendar.dart';
import 'package:lifevault/core/normalization/persian_normalizer.dart';

void main() {
  group('Shared Jalali Calendar Test Vectors', () {
    final file = File('../../test-vectors/calendar/jalali-gregorian.v1.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    test('leap years match test vectors', () {
      for (final item in data['leap_years'] as List<dynamic>) {
        final m = item as Map<String, dynamic>;
        final jy = m['jalali_year'] as int;
        expect(
          JalaliCalendar.isJalaliLeapYear(jy),
          m['is_leap'] as bool,
          reason: 'Leap year mismatch for $jy',
        );
        expect(
          JalaliCalendar.daysInJalaliMonth(jy, 12),
          m['esfand_days'] as int,
        );
      }
    });

    test('round-trip Jalali <-> Gregorian conversions match', () {
      for (final item in data['round_trip_conversions'] as List<dynamic>) {
        final m = item as Map<String, dynamic>;
        final jParts = (m['jalali'] as String).split('-').map(int.parse).toList();
        final gParts = (m['gregorian'] as String).split('-').map(int.parse).toList();

        final gActual = JalaliCalendar.toGregorian(jParts[0], jParts[1], jParts[2]);
        expect(gActual.year, gParts[0], reason: m['id'] as String);
        expect(gActual.month, gParts[1], reason: m['id'] as String);
        expect(gActual.day, gParts[2], reason: m['id'] as String);

        final jActual = JalaliCalendar.fromGregorian(gParts[0], gParts[1], gParts[2]);
        expect(jActual.formatIso(), m['jalali'] as String, reason: m['id'] as String);
      }
    });

    test('invalid Jalali dates are rejected', () {
      for (final item in data['invalid_jalali_dates'] as List<dynamic>) {
        final m = item as Map<String, dynamic>;
        expect(
          JalaliCalendar.isValidJalali(
            m['year'] as int,
            m['month'] as int,
            m['day'] as int,
          ),
          isFalse,
          reason: m['reason'] as String,
        );
      }
    });
  });

  group('Shared Persian/English Normalization Test Vectors', () {
    final file = File('../../test-vectors/normalization/persian-english.v1.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    test('normalization and index tokenization match test vectors', () {
      for (final item in data['normalization_cases'] as List<dynamic>) {
        final m = item as Map<String, dynamic>;
        final input = m['input'] as String;
        expect(
          PersianNormalizer.normalizeTextForSearch(input),
          m['expected_normalized'] as String,
          reason: m['id'] as String,
        );
        expect(
          PersianNormalizer.tokenizeForIndex(input),
          (m['expected_index_tokens'] as List<dynamic>).cast<String>(),
          reason: m['id'] as String,
        );
      }
    });

    test('query matching handles ZWNJ, Arabic glyphs, and Persian/Latin digits', () {
      for (final item in data['query_match_cases'] as List<dynamic>) {
        final m = item as Map<String, dynamic>;
        final tokens = PersianNormalizer.tokenizeForIndex(
          m['indexed_document_text'] as String,
        );
        for (final q in (m['matching_queries'] as List<dynamic>).cast<String>()) {
          expect(
            PersianNormalizer.matchesQuery(indexedTokens: tokens, query: q),
            isTrue,
            reason: 'Expected match for "$q"',
          );
        }
        for (final q in (m['non_matching_queries'] as List<dynamic>).cast<String>()) {
          expect(
            PersianNormalizer.matchesQuery(indexedTokens: tokens, query: q),
            isFalse,
            reason: 'Expected non-match for "$q"',
          );
        }
      }
    });
  });
}
