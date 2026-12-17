import 'dart:convert';

import 'package:flutter/services.dart';

import '../services/cloze_loader.dart';
import '../services/satz_loader.dart';
import 'curriculum.dart';

List<T> _rows<T>(Object? raw, T Function(Map<String, dynamic>) read) =>
    (raw as List? ?? const [])
        .map((row) => read(row as Map<String, dynamic>))
        .toList(growable: false);

List<String> _strings(Object? raw) =>
    List<String>.from(raw as List? ?? const [], growable: false);

class CourseStudyCatalog {
  const CourseStudyCatalog(this.levels, this.story);

  static const assetPath = 'assets/data/course_practice_units.json';
  static const storyPath = 'assets/data/hangul_l00.json';
  final List<CourseStudyLevel> levels;
  final CourseStudyStory story;

  static Future<CourseStudyCatalog> load([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;
    final data = await Future.wait([
      assets.loadString(assetPath),
      assets.loadString(storyPath),
    ]);
    return CourseStudyCatalog.fromJson(
      jsonDecode(data[0]) as Map<String, dynamic>,
      (jsonDecode(data[1]) as Map<String, dynamic>)['introduction']
          as Map<String, dynamic>,
    );
  }

  factory CourseStudyCatalog.fromJson(
    Map<String, dynamic> data,
    Map<String, dynamic> introduction,
  ) {
    if (data['schemaVersion'] != 1) {
      throw const FormatException('Unsupported course practice schema');
    }
    return CourseStudyCatalog(
      _rows(data['levels'], CourseStudyLevel.fromJson),
      CourseStudyStory.fromJson(introduction),
    );
  }

  CourseStudyUnit? unit(String id) => levels
      .expand((level) => level.units)
      .where((unit) => unit.id == id)
      .firstOrNull;

  CourseStudyLevel? level(String id) =>
      levels.where((level) => level.id == id).firstOrNull;
}

class CourseStudyLevel {
  CourseStudyLevel.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = CurriculumText.fromJson(json['title'] as Map<String, dynamic>),
      units = _rows(json['units'], CourseStudyUnit.fromJson),
      gate = CourseStudyGate.fromJson(json['gate'] as Map<String, dynamic>);

  final String id;
  final CurriculumText title;
  final List<CourseStudyUnit> units;
  final CourseStudyGate gate;
}

class CourseStudyUnit {
  CourseStudyUnit.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = CurriculumText.fromJson(json['title'] as Map<String, dynamic>),
      lesson = CurriculumText.fromJson(json['lesson'] as Map<String, dynamic>),
      lessonAudio = _rows(json['lessonAudio'], CourseStudyAudio.fromJson),
      reading = _rows(json['reading'], CourseStudyReading.fromJson),
      wordExamples = (json['wordExamples'] as Map<String, dynamic>? ?? const {})
          .map(
            (word, labels) =>
                MapEntry(word, Map<String, String>.from(labels as Map)),
          ),
      coreWords = _strings(json['coreWords']),
      extensionWords = _strings(json['extensionWords']),
      newLetters = _strings(json['newLetters']),
      usageNote = json['usageNote'] == null
          ? null
          : CurriculumText.fromJson(json['usageNote'] as Map<String, dynamic>),
      sentenceGame = _rows(json['sentenceGame'], SatzSentence.fromJson),
      clozeGame = _rows(json['clozeGame'], ClozeItem.fromJson),
      legacyTaskIds = _strings(json['legacyTaskIds']),
      objectivePractice = _rows(
        json['objectivePractice'],
        CourseStudyItem.fromJson,
      ),
      items = _rows(json['items'], CourseStudyItem.fromJson);

  final String id;
  final CurriculumText title;
  final CurriculumText lesson;
  final List<CourseStudyAudio> lessonAudio;
  final List<CourseStudyReading> reading;
  final Map<String, Map<String, String>> wordExamples;
  final List<String> coreWords;
  final List<String> extensionWords;
  final List<String> newLetters;
  final CurriculumText? usageNote;
  final List<SatzSentence> sentenceGame;
  final List<ClozeItem> clozeGame;
  final List<String> legacyTaskIds;
  final List<CourseStudyItem> objectivePractice;
  final List<CourseStudyItem> items;
}

class CourseStudyReading {
  CourseStudyReading.fromJson(Map<String, dynamic> json)
    : text = json['text'] as String,
      modelFirst = json['mode'] == 'model_first',
      sound = json['sound'] as String?,
      audio = _rows(json['audio'], CourseStudyAudio.fromJson);

  final String text;
  final bool modelFirst;
  final String? sound;
  final List<CourseStudyAudio> audio;
}

class CourseStudyGate {
  CourseStudyGate.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      items = _rows(json['items'], CourseStudyItem.fromJson);

  final String id;
  final List<CourseStudyItem> items;
}

class CourseStudyAudio {
  const CourseStudyAudio(
    this.textKo, {
    this.speaker = '',
    this.voice = 'auto',
    this.pauseMs = 0,
    this.rateMultiplier = 1,
  });

  factory CourseStudyAudio.fromJson(Map<String, dynamic> json) =>
      CourseStudyAudio(
        json['textKo'] as String,
        speaker: json['speaker'] as String? ?? '',
        voice: json['voice'] as String? ?? 'auto',
        pauseMs: json['pauseMs'] as int? ?? 0,
        rateMultiplier: (json['rateMultiplier'] as num?)?.toDouble() ?? 1,
      );

  final String textKo;
  final String speaker;
  final String voice;
  final int pauseMs;
  final double rateMultiplier;
}

class CourseStudyItem {
  CourseStudyItem.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      kind = json['kind'] as String,
      role = json['role'] as String? ?? (json['id'] as String).split('.').last,
      responseMode = json['responseMode'] as String?,
      skill = json['skill'] as String,
      sourceKo = json['sourceKo'] as String,
      sourceImage = json['sourceImage'] as String?,
      sourceAnimation = json['sourceAnimation'] as String?,
      modelKo = json['modelKo'] as String,
      prompt = CurriculumText.fromJson(json['prompt'] as Map<String, dynamic>),
      feedback = CurriculumText.fromJson(
        json['feedback'] as Map<String, dynamic>,
      ),
      choices = _strings(json['choices']),
      answerIndex = json['answerIndex'] as int?,
      accepted = _strings(json['accepted']),
      audio = _rows(json['audio'], CourseStudyAudio.fromJson),
      partnerAudio = _rows(json['partnerAudio'], CourseStudyAudio.fromJson),
      learnerOpens = json['learnerOpens'] == true,
      modelAudio = _rows(json['modelAudio'], CourseStudyAudio.fromJson),
      criteriaKo = _strings(json['criteriaKo']),
      criteria = (json['criteria'] as Map<String, dynamic>? ?? const {}).map(
        (lang, entries) => MapEntry(lang, _strings(entries)),
      );

  final String id;
  final String kind;
  final String role;
  final String? responseMode;
  final String skill;
  final String sourceKo;
  final String? sourceImage;
  final String? sourceAnimation;
  final String modelKo;
  final CurriculumText prompt;
  final CurriculumText feedback;
  final List<String> choices;
  final int? answerIndex;
  final List<String> accepted;
  final List<CourseStudyAudio> audio;
  final List<CourseStudyAudio> modelAudio;
  final List<CourseStudyAudio> partnerAudio;
  final bool learnerOpens;
  final List<String> criteriaKo;
  final Map<String, List<String>> criteria;
  List<String> criteriaFor(String lang) => criteria[lang] ?? criteriaKo;
}

class CourseStudyStory {
  CourseStudyStory.fromJson(Map<String, dynamic> json)
    : text = Map<String, dynamic>.from(json['text'] as Map<String, dynamic>)
          .map((lang, lines) => MapEntry(lang, _strings(lines))),
      firstSyllable = json['firstSyllable'] as String,
      recall = CurriculumText.fromJson(
        json['activities'][0]['prompt'] as Map<String, dynamic>,
      ),
      example = CurriculumText.fromJson(
        json['activities'][0]['exampleResponse'] as Map<String, dynamic>,
      ),
      assembly = CurriculumText.fromJson(
        json['activities'][1]['prompt'] as Map<String, dynamic>,
      ),
      afterPlacement = [
        for (final prompt
            in json['activities'][1]['afterPlacement'] as List? ?? const [])
          CurriculumText.fromJson(prompt as Map<String, dynamic>),
      ],
      letters = _strings(json['activities'][1]['letters']);

  final Map<String, List<String>> text;
  final String firstSyllable;
  final CurriculumText recall;
  final CurriculumText example;
  final CurriculumText assembly;
  final List<CurriculumText> afterPlacement;

  CurriculumText assemblyPrompt(int placed) {
    if (placed <= 0 || afterPlacement.isEmpty) return assembly;
    return afterPlacement[(placed - 1).clamp(0, afterPlacement.length - 1)];
  }

  final List<String> letters;
}
