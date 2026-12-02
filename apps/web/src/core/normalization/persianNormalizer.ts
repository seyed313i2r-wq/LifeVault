// SPDX-License-Identifier: GPL-3.0-or-later

const ZWNJ = '\u200c';

const STRIPPED_CONTROLS = new Set([
  0x200b, 0x200d, 0x200e, 0x200f,
  0x202a, 0x202b, 0x202c, 0x202d, 0x202e,
  0x2066, 0x2067, 0x2068, 0x2069,
  0xfeff,
]);

const CHAR_MAP: Record<number, number> = {
  0x064a: 0x06cc,
  0x0649: 0x06cc,
  0x06d2: 0x06cc,
  0x06cd: 0x06cc,
  0x06ce: 0x06cc,
  0x0626: 0x06cc,
  0x0643: 0x06a9,
  0x06aa: 0x06a9,
  0x0629: 0x0647,
  0x06c0: 0x0647,
  0x0622: 0x0627,
  0x0623: 0x0627,
  0x0625: 0x0627,
  0x0671: 0x0627,
  0x0624: 0x0648,
};

const SPLIT_PATTERN = /[\s/\-_.,،؛:()[\]"'«»]+/;

export function normalizeTextForSearch(input: string): string {
  const nfc = input.normalize('NFC');
  let out = '';
  for (const ch of nfc) {
    const cp = ch.codePointAt(0)!;
    if (STRIPPED_CONTROLS.has(cp)) continue;
    if ((cp >= 0x064b && cp <= 0x065f) || cp === 0x0670 || cp === 0x0640) {
      continue;
    }
    if (cp >= 0x06f0 && cp <= 0x06f9) {
      out += String(cp - 0x06f0);
      continue;
    }
    if (cp >= 0x0660 && cp <= 0x0669) {
      out += String(cp - 0x0660);
      continue;
    }
    const mapped = CHAR_MAP[cp];
    if (mapped !== undefined) {
      out += String.fromCodePoint(mapped);
      continue;
    }
    out += ch.toLowerCase();
  }
  return out;
}

export function tokenizeForIndex(input: string): string[] {
  const normalized = normalizeTextForSearch(input);
  const words = normalized.split(SPLIT_PATTERN).filter(Boolean);
  const seen = new Set<string>();
  const tokens: string[] = [];

  const emit = (t: string) => {
    if (t && !seen.has(t)) {
      seen.add(t);
      tokens.push(t);
    }
  };

  for (const word of words) {
    if (word.includes(ZWNJ)) {
      emit(word.replaceAll(ZWNJ, ''));
      for (const part of word.split(ZWNJ)) {
        emit(part);
      }
    } else {
      emit(word);
    }
  }
  return tokens;
}

export function tokenizeQuery(query: string): string[] {
  const normalized = normalizeTextForSearch(query).replaceAll(ZWNJ, ' ');
  const seen = new Set<string>();
  const tokens: string[] = [];
  for (const token of normalized.split(SPLIT_PATTERN)) {
    if (token && !seen.has(token)) {
      seen.add(token);
      tokens.push(token);
    }
  }
  return tokens;
}

export function matchesQuery(indexedTokens: string[], query: string): boolean {
  const queryTokens = tokenizeQuery(query);
  if (queryTokens.length === 0) return true;
  return queryTokens.every((q) => indexedTokens.some((t) => t.includes(q)));
}
