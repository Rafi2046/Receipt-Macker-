import 'package:flutter/widgets.dart' show StringCharacters;

/// Up to two initials from a display name, one per word.
///
/// Works on grapheme clusters, so a Bangla initial keeps a whole letter or
/// conjunct (e.g. "রহিম উদ্দিন" gives "রউ", "ক্ষমা" gives "ক্ষ"). Vowel signs
/// and other marks that ride on the letter are dropped, as initials are
/// letters only: "ক্লায়েন্ট নেই" gives "ক্লন", not "ক্লানে".
abstract final class Initials {
  static String of(String name, {int max = 2}) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(max).map(_firstLetter);
    return letters.join().toUpperCase();
  }

  /// Bangla dependent vowel signs (া ি ী ু ূ ৃ ৄ ে ৈ ো ৌ ৗ ৢ ৣ) and
  /// candrabindu, anusvara and visarga (ঁ ং ঃ).
  static final _marks = RegExp(
    '[ঁ-ঃা-ৄেৈ'
    'োৌৗৢৣ]',
  );

  static String _firstLetter(String word) {
    final chars = word.characters;
    final first = chars.first;
    // Older text engines split a conjunct after the hasant: join it back.
    final letter = chars.length > 1 && first.endsWith('্')
        ? chars.take(2).join()
        : first;
    final bare = letter.replaceAll(_marks, '');
    return bare.isEmpty ? letter : bare;
  }
}
