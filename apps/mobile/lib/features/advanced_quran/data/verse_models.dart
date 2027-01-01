/// A single Qur'an verse reference, e.g. 2:255 (Al-Baqarah, Ayat al-Kursi).
class VerseRef {
  final int surah;
  final int ayah;

  const VerseRef({required this.surah, required this.ayah});

  /// `2:255` — the conventional citation format.
  String get label => '$surah:$ayah';

  @override
  bool operator ==(Object other) =>
      other is VerseRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => label;
}

/// The Arabic text of one verse plus the mushaf page it sits on and its
/// global (Uthmani) number — everything the reader needs to deep-link
/// straight to this verse (`initialSurah` + `initialAyahUQNumber`).
class VerseText {
  final VerseRef ref;
  final String text;
  final int page;
  final int uqNumber;

  const VerseText({
    required this.ref,
    required this.text,
    required this.page,
    required this.uqNumber,
  });
}
