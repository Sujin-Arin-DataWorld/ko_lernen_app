import '../../l10n/generated/app_localizations.dart';
import '../../models/hanok_estate.dart';
import '../../models/sarangchae_construction.dart';

/// Materials that come as several pieces. English needs "them" instead of "it".
const _severalPieces = {1, 2, 3, 5, 6, 8, 9, 11, 13, 14, 15};

bool hanokRuinSeveralPieces(int stage) =>
    stage > SarangchaeConstruction.stageCount || _severalPieces.contains(stage);

/// Title and sentence of the material that lies ready for season stage [stage].
(String, String) hanokRuinMaterialCopy(AppL10n t, int stage) {
  final (building, own) = HanokEstate.at(stage);
  return switch (building) {
    HanokEstateBuilding.changgo => _changgoMaterial(t, own),
    HanokEstateBuilding.jungmunganchae => _jungmunMaterial(t, own),
    _ => _sarangchaeMaterial(t, own),
  };
}

/// What stands after a stage: the Korean term, its meaning, title and sentence.
typedef HanokStageCopy = ({
  String term,
  String gloss,
  String title,
  String body,
});

/// Null only while the Sarangchae catalog is not loaded.
HanokStageCopy? hanokRuinResultCopy(
  AppL10n t,
  int stage, {
  required SarangchaeConstruction? construction,
  required String language,
}) {
  final (building, own) = HanokEstate.at(stage);
  if (building == HanokEstateBuilding.changgo) {
    return _changgoResult(t, own);
  }
  if (building == HanokEstateBuilding.jungmunganchae) {
    return _jungmunResult(t, own);
  }
  final entry = construction?.stage(own);
  return entry == null
      ? null
      : (
          term: entry.term,
          gloss: entry.text('gloss', language),
          title: entry.text('title', language),
          body: entry.text('caption', language),
        );
}

(String, String) _sarangchaeMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokRuinMaterial1Title, t.hanokRuinMaterial1Body),
  2 => (t.hanokRuinMaterial2Title, t.hanokRuinMaterial2Body),
  3 => (t.hanokRuinMaterial3Title, t.hanokRuinMaterial3Body),
  4 => (t.hanokRuinMaterial4Title, t.hanokRuinMaterial4Body),
  5 => (t.hanokRuinMaterial5Title, t.hanokRuinMaterial5Body),
  6 => (t.hanokRuinMaterial6Title, t.hanokRuinMaterial6Body),
  7 => (t.hanokRuinMaterial7Title, t.hanokRuinMaterial7Body),
  8 => (t.hanokRuinMaterial8Title, t.hanokRuinMaterial8Body),
  9 => (t.hanokRuinMaterial9Title, t.hanokRuinMaterial9Body),
  10 => (t.hanokRuinMaterial10Title, t.hanokRuinMaterial10Body),
  11 => (t.hanokRuinMaterial11Title, t.hanokRuinMaterial11Body),
  12 => (t.hanokRuinMaterial12Title, t.hanokRuinMaterial12Body),
  13 => (t.hanokRuinMaterial13Title, t.hanokRuinMaterial13Body),
  14 => (t.hanokRuinMaterial14Title, t.hanokRuinMaterial14Body),
  15 => (t.hanokRuinMaterial15Title, t.hanokRuinMaterial15Body),
  _ => (t.hanokRuinMaterial16Title, t.hanokRuinMaterial16Body),
};

(String, String) _changgoMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokChanggoMaterial1Title, t.hanokChanggoMaterial1Body),
  2 => (t.hanokChanggoMaterial2Title, t.hanokChanggoMaterial2Body),
  3 => (t.hanokChanggoMaterial3Title, t.hanokChanggoMaterial3Body),
  4 => (t.hanokChanggoMaterial4Title, t.hanokChanggoMaterial4Body),
  5 => (t.hanokChanggoMaterial5Title, t.hanokChanggoMaterial5Body),
  6 => (t.hanokChanggoMaterial6Title, t.hanokChanggoMaterial6Body),
  7 => (t.hanokChanggoMaterial7Title, t.hanokChanggoMaterial7Body),
  _ => (t.hanokChanggoMaterial8Title, t.hanokChanggoMaterial8Body),
};

HanokStageCopy _changgoResult(AppL10n t, int stage) => switch (stage) {
  1 => (
    term: '막돌',
    gloss: t.hanokChanggoResult1Gloss,
    title: t.hanokChanggoResult1Title,
    body: t.hanokChanggoResult1Body,
  ),
  2 => (
    term: '기둥',
    gloss: t.hanokChanggoResult2Gloss,
    title: t.hanokChanggoResult2Title,
    body: t.hanokChanggoResult2Body,
  ),
  3 => (
    term: '도리',
    gloss: t.hanokChanggoResult3Gloss,
    title: t.hanokChanggoResult3Title,
    body: t.hanokChanggoResult3Body,
  ),
  4 => (
    term: '처마',
    gloss: t.hanokChanggoResult4Gloss,
    title: t.hanokChanggoResult4Title,
    body: t.hanokChanggoResult4Body,
  ),
  5 => (
    term: '바탕널',
    gloss: t.hanokChanggoResult5Gloss,
    title: t.hanokChanggoResult5Title,
    body: t.hanokChanggoResult5Body,
  ),
  6 => (
    term: '용마루',
    gloss: t.hanokChanggoResult6Gloss,
    title: t.hanokChanggoResult6Title,
    body: t.hanokChanggoResult6Body,
  ),
  7 => (
    term: '판벽',
    gloss: t.hanokChanggoResult7Gloss,
    title: t.hanokChanggoResult7Title,
    body: t.hanokChanggoResult7Body,
  ),
  _ => (
    term: '판문',
    gloss: t.hanokChanggoResult8Gloss,
    title: t.hanokChanggoResult8Title,
    body: t.hanokChanggoResult8Body,
  ),
};

(String, String) _jungmunMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokJungmunMaterial1Title, t.hanokJungmunMaterial1Body),
  2 => (t.hanokJungmunMaterial2Title, t.hanokJungmunMaterial2Body),
  3 => (t.hanokJungmunMaterial3Title, t.hanokJungmunMaterial3Body),
  4 => (t.hanokJungmunMaterial4Title, t.hanokJungmunMaterial4Body),
  5 => (t.hanokJungmunMaterial5Title, t.hanokJungmunMaterial5Body),
  6 => (t.hanokJungmunMaterial6Title, t.hanokJungmunMaterial6Body),
  7 => (t.hanokJungmunMaterial7Title, t.hanokJungmunMaterial7Body),
  8 => (t.hanokJungmunMaterial8Title, t.hanokJungmunMaterial8Body),
  9 => (t.hanokJungmunMaterial9Title, t.hanokJungmunMaterial9Body),
  10 => (t.hanokJungmunMaterial10Title, t.hanokJungmunMaterial10Body),
  11 => (t.hanokJungmunMaterial11Title, t.hanokJungmunMaterial11Body),
  _ => (t.hanokJungmunMaterial12Title, t.hanokJungmunMaterial12Body),
};

HanokStageCopy _jungmunResult(AppL10n t, int stage) => switch (stage) {
  1 => (
    term: '통로',
    gloss: t.hanokJungmunResult1Gloss,
    title: t.hanokJungmunResult1Title,
    body: t.hanokJungmunResult1Body,
  ),
  2 => (
    term: '돌계단',
    gloss: t.hanokJungmunResult2Gloss,
    title: t.hanokJungmunResult2Title,
    body: t.hanokJungmunResult2Body,
  ),
  3 => (
    term: '기둥',
    gloss: t.hanokJungmunResult3Gloss,
    title: t.hanokJungmunResult3Title,
    body: t.hanokJungmunResult3Body,
  ),
  4 => (
    term: '뼈대',
    gloss: t.hanokJungmunResult4Gloss,
    title: t.hanokJungmunResult4Title,
    body: t.hanokJungmunResult4Body,
  ),
  5 => (
    term: '맞배지붕',
    gloss: t.hanokJungmunResult5Gloss,
    title: t.hanokJungmunResult5Title,
    body: t.hanokJungmunResult5Body,
  ),
  6 => (
    term: '지붕',
    gloss: t.hanokJungmunResult6Gloss,
    title: t.hanokJungmunResult6Title,
    body: t.hanokJungmunResult6Body,
  ),
  7 => (
    term: '기왓골',
    gloss: t.hanokJungmunResult7Gloss,
    title: t.hanokJungmunResult7Title,
    body: t.hanokJungmunResult7Body,
  ),
  8 => (
    term: '회벽',
    gloss: t.hanokJungmunResult8Gloss,
    title: t.hanokJungmunResult8Title,
    body: t.hanokJungmunResult8Body,
  ),
  9 => (
    term: '구들장',
    gloss: t.hanokJungmunResult9Gloss,
    title: t.hanokJungmunResult9Title,
    body: t.hanokJungmunResult9Body,
  ),
  10 => (
    term: '마룻널',
    gloss: t.hanokJungmunResult10Gloss,
    title: t.hanokJungmunResult10Title,
    body: t.hanokJungmunResult10Body,
  ),
  11 => (
    term: '문지방',
    gloss: t.hanokJungmunResult11Gloss,
    title: t.hanokJungmunResult11Title,
    body: t.hanokJungmunResult11Body,
  ),
  _ => (
    term: '중문간채',
    gloss: t.hanokJungmunResult12Gloss,
    title: t.hanokJungmunResult12Title,
    body: t.hanokJungmunResult12Body,
  ),
};
