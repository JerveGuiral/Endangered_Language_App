class WordEntry {
  final String id;
  final String languageFamily;
  final String specificDialect;
  final String orthography;
  final String audioUrl;
  final String? ipaGuess;
  final String englishGloss;
  final String? tagalogGloss;
  final String culturalNote;
  final String contributor;

  WordEntry({
    required this.id,
    required this.languageFamily,
    required this.specificDialect,
    required this.orthography,
    required this.audioUrl,
    this.ipaGuess,
    required this.englishGloss,
    this.tagalogGloss,
    required this.culturalNote,
    required this.contributor,
  });

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    return WordEntry(
      id: json['id'],
      languageFamily: json['language_family'],
      specificDialect: json['specific_dialect'],
      orthography: json['orthography'],
      audioUrl: json['audio_url'],
      ipaGuess: json['ipa_guess'],
      englishGloss: json['english_gloss'],
      tagalogGloss: json['tagalog_gloss'],
      culturalNote: json['cultural_note'],
      contributor: json['contributor'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'language_family': languageFamily,
      'specific_dialect': specificDialect,
      'orthography': orthography,
      'audio_url': audioUrl,
      'ipa_guess': ipaGuess,
      'english_gloss': englishGloss,
      'tagalog_gloss': tagalogGloss,
      'cultural_note': culturalNote,
      'contributor': contributor,
    };
  }
}
