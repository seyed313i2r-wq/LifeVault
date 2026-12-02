// SPDX-License-Identifier: GPL-3.0-or-later

import { describe, expect, it } from 'vitest';
import calendarVectors from '../../../../../test-vectors/calendar/jalali-gregorian.v1.json';
import normVectors from '../../../../../test-vectors/normalization/persian-english.v1.json';
import {
  daysInJalaliMonth,
  formatJalaliIso,
  gregorianIsoToJalali,
  isJalaliLeapYear,
  isValidJalali,
  jalaliToGregorianIso,
} from '../calendar/jalaliCalendar';
import {
  decryptBlobChunked,
  encryptBlobChunked,
  initializeVaultCrypto,
  unlockWithPassphrase,
  zeroizeVaultKeys,
} from '../crypto/vaultCrypto';
import {
  matchesQuery,
  normalizeTextForSearch,
  tokenizeForIndex,
} from '../normalization/persianNormalizer';

describe('Shared Jalali Calendar Test Vectors (TS)', () => {
  it('matches leap years and Esfand days', () => {
    for (const item of calendarVectors.leap_years) {
      expect(isJalaliLeapYear(item.jalali_year)).toBe(item.is_leap);
      expect(daysInJalaliMonth(item.jalali_year, 12)).toBe(item.esfand_days);
    }
  });

  it('matches round-trip Jalali <-> Gregorian conversions', () => {
    for (const item of calendarVectors.round_trip_conversions) {
      const [jy, jm, jd] = item.jalali.split('-').map(Number);
      expect(jalaliToGregorianIso(jy, jm, jd)).toBe(item.gregorian);
      expect(formatJalaliIso(gregorianIsoToJalali(item.gregorian))).toBe(item.jalali);
    }
  });

  it('rejects invalid Jalali dates', () => {
    for (const item of calendarVectors.invalid_jalali_dates) {
      expect(isValidJalali(item.year, item.month, item.day)).toBe(false);
    }
  });
});

describe('Shared Persian/English Normalization Test Vectors (TS)', () => {
  it('matches normalization and index tokens', () => {
    for (const c of normVectors.normalization_cases) {
      expect(normalizeTextForSearch(c.input)).toBe(c.expected_normalized);
      expect(tokenizeForIndex(c.input)).toEqual(c.expected_index_tokens);
    }
  });

  it('handles ZWNJ, Arabic glyphs, and Persian/Latin digits in queries', () => {
    for (const c of normVectors.query_match_cases) {
      const tokens = tokenizeForIndex(c.indexed_document_text);
      for (const q of c.matching_queries) {
        expect(matchesQuery(tokens, q)).toBe(true);
      }
      for (const q of c.non_matching_queries) {
        expect(matchesQuery(tokens, q)).toBe(false);
      }
    }
  });
});

describe('Web Crypto Envelope & Chunked LVBL Round-Trip', () => {
  it('initializes, unlocks, encrypts/decrypts multi-chunk blobs, and detects tampering', async () => {
    const vaultId = '4c696665-5661-4c75-8c74-000000000001';
    const t0 = performance.now();
    const { header, keys } = await initializeVaultCrypto(
      vaultId,
      'web-strong-passphrase-۱۴۰۵',
    );
    const kdfMs = Math.round(performance.now() - t0);
    // eslint-disable-next-line no-console
    console.log(`Web Argon2id (19 MiB, t=4, p=1) WASM time: ${kdfMs} ms`);

    await expect(unlockWithPassphrase(header, 'wrong-passphrase')).rejects.toThrow();

    const unlocked = await unlockWithPassphrase(header, 'web-strong-passphrase-۱۴۰۵');
    expect(unlocked.dbKey).toEqual(keys.dbKey);
    expect(unlocked.blobRootKey).toEqual(keys.blobRootKey);

    const blobId = 'a1b2c3d4-e5f6-4789-8abc-000000000002';
    const bigPlain = new Uint8Array(1048576 + 7777);
    for (let i = 0; i < bigPlain.length; i++) bigPlain[i] = i % 251;

    const enc = await encryptBlobChunked(unlocked.blobRootKey, blobId, bigPlain);
    const dec = await decryptBlobChunked(unlocked.blobRootKey, blobId, enc);
    expect(dec).toEqual(bigPlain);

    const tampered = new Uint8Array(enc);
    tampered[tampered.length - 20] ^= 0xff;
    await expect(decryptBlobChunked(unlocked.blobRootKey, blobId, tampered)).rejects.toThrow();

    zeroizeVaultKeys(keys);
    zeroizeVaultKeys(unlocked);
  });
});
