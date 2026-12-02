// SPDX-License-Identifier: GPL-3.0-or-later

/// Deterministic Persian + English search normalizer matching
/// `specs/v1/text-normalization/text-normalization.v1.md`.
class PersianNormalizer {
  PersianNormalizer._();

  static const int _zwnj = 0x200C;

  static const Set<int> _strippedControls = {
    0x200B, // ZWSP
    0x200D, // ZWJ
    0x200E, // LRM
    0x200F, // RLM
    0x202A, 0x202B, 0x202C, 0x202D, 0x202E,
    0x2066, 0x2067, 0x2068, 0x2069,
    0xFEFF, // BOM
  };

  static const Map<int, int> _charMap = {
    // Yeh forms -> Persian Yeh (U+06CC)
    0x064A: 0x06CC,
    0x0649: 0x06CC,
    0x06D2: 0x06CC,
    0x06CD: 0x06CC,
    0x06CE: 0x06CC,
    0x0626: 0x06CC,
    // Kaf forms -> Persian Kaf (U+06A9)
    0x0643: 0x06A9,
    0x06AA: 0x06A9,
    // Heh forms -> Heh (U+0647)
    0x0629: 0x0647,
    0x06C0: 0x0647,
    // Alef forms -> Alef (U+0627)
    0x0622: 0x0627,
    0x0623: 0x0627,
    0x0625: 0x0627,
    0x0671: 0x0627,
    // Waw hamza -> Waw (U+0648)
    0x0624: 0x0648,
  };

  static final RegExp _splitPattern = RegExp(r'[\s/\-_\.,،؛:\(\)\[\]"\x27«»]+');

  static String normalizeTextForSearch(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (_strippedControls.contains(rune)) continue;
      // Strip Arabic diacritics & Tatweel (U+064B..U+065F, U+0670, U+0640)
      if ((rune >= 0x064B && rune <= 0x065F) || rune == 0x0670 || rune == 0x0640) {
        continue;
      }
      // Persian digits U+06F0..U+06F9 -> ASCII 0..9
      if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + (rune - 0x06F0));
        continue;
      }
      // Arabic-Indic digits U+0660..U+0669 -> ASCII 0..9
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + (rune - 0x0660));
        continue;
      }
      final mapped = _charMap[rune];
      if (mapped != null) {
        buffer.writeCharCode(mapped);
        continue;
      }
      buffer.write(String.fromCharCode(rune).toLowerCase());
    }
    return buffer.toString();
  }

  /// Emits deduplicated normalized tokens including ZWNJ joined+split expansion.
  static List<String> tokenizeForIndex(String input) {
    final normalized = normalizeTextForSearch(input);
    final rawWords = normalized.split(_splitPattern).where((w) => w.isNotEmpty);
    final seen = <String>{};
    final result = <String>[];

    void emit(String token) {
      if (token.isNotEmpty && seen.add(token)) {
        result.add(token);
      }
    }

    for (final word in rawWords) {
      if (word.codeUnits.contains(_zwnj)) {
        final joined = word.replaceAll(String.fromCharCode(_zwnj), '');
        emit(joined);
        for (final part in word.split(String.fromCharCode(_zwnj))) {
          emit(part);
        }
      } else {
        emit(word);
      }
    }
    return result;
  }

  /// Tokenizes a user search query with ZWNJ split tolerance.
  static List<String> tokenizeQuery(String query) {
    final normalized = normalizeTextForSearch(query).replaceAll(String.fromCharCode(_zwnj), ' ');
    final seen = <String>{};
    final result = <String>[];
    for (final token in normalized.split(_splitPattern)) {
      if (token.isNotEmpty && seen.add(token)) {
        result.add(token);
      }
    }
    return result;
  }

  /// Matches if every query token appears as a substring or prefix of any indexed token,
  /// or directly inside the normalized joined field text.
  static bool matchesQuery({
    required List<String> indexedTokens,
    required String query,
  }) {
    final queryTokens = tokenizeQuery(query);
    if (queryTokens.isEmpty) return true;
    for (final q in queryTokens) {
      final matched = indexedTokens.any((t) => t.contains(q));
      if (!matched) return false;
    }
    return true;
  }
}
