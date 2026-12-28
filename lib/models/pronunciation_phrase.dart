import 'scenario.dart' show LearnerLevel;

/// A recording target, with glosses and pronunciation notes when available.
class PronunciationLine {
  const PronunciationLine({
    required this.id,
    required this.ko,
    this.de = '',
    this.en = '',
    this.focus = '',
    this.voice = 'auto',
    this.deDisplay,
    this.focusDe,
    this.focusEn,
  });

  final String id;
  final String voice;
  final String ko;
  final String de;

  /// Optional line breaks for the printed translation, with identical wording.
  final String? deDisplay;
  final String en;
  final String focus;
  final String? focusDe;
  final String? focusEn;

  String? localizedFocus(String languageCode) => switch (languageCode) {
    'de' => focusDe,
    'en' => focusEn,
    _ => null,
  };
}

/// A reviewed, CEFR-graded sentence in the free pronunciation studio.
class PronunciationPhrase extends PronunciationLine {
  const PronunciationPhrase({
    required super.id,
    required this.level,
    required super.ko,
    required super.de,
    required super.en,
    required super.focus,
    super.deDisplay,
    super.focusDe,
    super.focusEn,
  });

  final LearnerLevel level;

  factory PronunciationPhrase.fromJson(Map<String, dynamic> json) {
    final levelCode = _requiredString(json, 'level');
    final level = LearnerLevel.fromCode(levelCode);
    if (level == null) {
      throw FormatException('Unsupported pronunciation level: $levelCode');
    }

    final id = _requiredString(json, 'id');
    final idMatch = RegExp(r'^pronunciation_(a1|a2|b1|b2|c1|c2)_\d+$')
        .firstMatch(id);
    if (idMatch == null) {
      throw FormatException('Invalid pronunciation phrase id: $id');
    }
    if (idMatch.group(1) != level.code) {
      throw FormatException(
        'Pronunciation phrase id level disagrees with level: $id / $levelCode',
      );
    }

    final de = _requiredString(json, 'de');
    final deDisplay = json['deDisplay'] == null
        ? null
        : _requiredString(json, 'deDisplay');
    if (deDisplay != null && deDisplay.split('\n').join(' ') != de) {
      throw FormatException(
        'The display translation must match the German text: $id',
      );
    }

    return PronunciationPhrase(
      id: id,
      level: level,
      ko: _requiredString(json, 'ko'),
      de: de,
      deDisplay: deDisplay,
      en: _requiredString(json, 'en'),
      focus: _requiredString(json, 'focus'),
      focusDe: json['focusDe'] == null
          ? null
          : _requiredString(json, 'focusDe'),
      focusEn: json['focusEn'] == null
          ? null
          : _requiredString(json, 'focusEn'),
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Pronunciation phrase $key must be a non-empty string',
      );
    }
    return value.trim();
  }
}
