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
    HanokEstateBuilding.araechae => _araeMaterial(t, own),
    HanokEstateBuilding.southPrivy => _privyMaterial(t, own),
    HanokEstateBuilding.anchae => _anchaeMaterial(t, own),
    HanokEstateBuilding.anchaeStore => _storeMaterial(t, own),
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
  if (building == HanokEstateBuilding.araechae) {
    return _araeResult(t, own);
  }
  if (building == HanokEstateBuilding.southPrivy) {
    return _privyResult(t, own);
  }
  if (building == HanokEstateBuilding.anchae) {
    return _anchaeResult(t, own);
  }
  if (building == HanokEstateBuilding.anchaeStore) {
    return _storeResult(t, own);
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

(String, String) _araeMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokAraeMaterial1Title, t.hanokAraeMaterial1Body),
  2 => (t.hanokAraeMaterial2Title, t.hanokAraeMaterial2Body),
  3 => (t.hanokAraeMaterial3Title, t.hanokAraeMaterial3Body),
  4 => (t.hanokAraeMaterial4Title, t.hanokAraeMaterial4Body),
  5 => (t.hanokAraeMaterial5Title, t.hanokAraeMaterial5Body),
  6 => (t.hanokAraeMaterial6Title, t.hanokAraeMaterial6Body),
  7 => (t.hanokAraeMaterial7Title, t.hanokAraeMaterial7Body),
  8 => (t.hanokAraeMaterial8Title, t.hanokAraeMaterial8Body),
  9 => (t.hanokAraeMaterial9Title, t.hanokAraeMaterial9Body),
  10 => (t.hanokAraeMaterial10Title, t.hanokAraeMaterial10Body),
  11 => (t.hanokAraeMaterial11Title, t.hanokAraeMaterial11Body),
  _ => (t.hanokAraeMaterial12Title, t.hanokAraeMaterial12Body),
};

HanokStageCopy _araeResult(AppL10n t, int stage) => switch (stage) {
  1 => (
    term: '말뚝',
    gloss: t.hanokAraeResult1Gloss,
    title: t.hanokAraeResult1Title,
    body: t.hanokAraeResult1Body,
  ),
  2 => (
    term: '자연석',
    gloss: t.hanokAraeResult2Gloss,
    title: t.hanokAraeResult2Title,
    body: t.hanokAraeResult2Body,
  ),
  3 => (
    term: '바닥틀',
    gloss: t.hanokAraeResult3Gloss,
    title: t.hanokAraeResult3Title,
    body: t.hanokAraeResult3Body,
  ),
  4 => (
    term: '종도리',
    gloss: t.hanokAraeResult4Gloss,
    title: t.hanokAraeResult4Title,
    body: t.hanokAraeResult4Body,
  ),
  5 => (
    term: '간격',
    gloss: t.hanokAraeResult5Gloss,
    title: t.hanokAraeResult5Title,
    body: t.hanokAraeResult5Body,
  ),
  6 => (
    term: '그늘',
    gloss: t.hanokAraeResult6Gloss,
    title: t.hanokAraeResult6Title,
    body: t.hanokAraeResult6Body,
  ),
  7 => (
    term: '암키와',
    gloss: t.hanokAraeResult7Gloss,
    title: t.hanokAraeResult7Title,
    body: t.hanokAraeResult7Body,
  ),
  8 => (
    term: '문틀',
    gloss: t.hanokAraeResult8Gloss,
    title: t.hanokAraeResult8Title,
    body: t.hanokAraeResult8Body,
  ),
  9 => (
    term: '온기',
    gloss: t.hanokAraeResult9Gloss,
    title: t.hanokAraeResult9Title,
    body: t.hanokAraeResult9Body,
  ),
  10 => (
    term: '툇마루',
    gloss: t.hanokAraeResult10Gloss,
    title: t.hanokAraeResult10Title,
    body: t.hanokAraeResult10Body,
  ),
  11 => (
    term: '살문',
    gloss: t.hanokAraeResult11Gloss,
    title: t.hanokAraeResult11Title,
    body: t.hanokAraeResult11Body,
  ),
  _ => (
    term: '아랫채',
    gloss: t.hanokAraeResult12Gloss,
    title: t.hanokAraeResult12Title,
    body: t.hanokAraeResult12Body,
  ),
};

(String, String) _privyMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokPrivyMaterial1Title, t.hanokPrivyMaterial1Body),
  2 => (t.hanokPrivyMaterial2Title, t.hanokPrivyMaterial2Body),
  3 => (t.hanokPrivyMaterial3Title, t.hanokPrivyMaterial3Body),
  4 => (t.hanokPrivyMaterial4Title, t.hanokPrivyMaterial4Body),
  5 => (t.hanokPrivyMaterial5Title, t.hanokPrivyMaterial5Body),
  6 => (t.hanokPrivyMaterial6Title, t.hanokPrivyMaterial6Body),
  7 => (t.hanokPrivyMaterial7Title, t.hanokPrivyMaterial7Body),
  8 => (t.hanokPrivyMaterial8Title, t.hanokPrivyMaterial8Body),
  _ => (t.hanokPrivyMaterial9Title, t.hanokPrivyMaterial9Body),
};

HanokStageCopy _privyResult(AppL10n t, int stage) => switch (stage) {
  1 => (
    term: '받침돌',
    gloss: t.hanokPrivyResult1Gloss,
    title: t.hanokPrivyResult1Title,
    body: t.hanokPrivyResult1Body,
  ),
  2 => (
    term: '여섯 개',
    gloss: t.hanokPrivyResult2Gloss,
    title: t.hanokPrivyResult2Title,
    body: t.hanokPrivyResult2Body,
  ),
  3 => (
    term: '짜임',
    gloss: t.hanokPrivyResult3Gloss,
    title: t.hanokPrivyResult3Title,
    body: t.hanokPrivyResult3Body,
  ),
  4 => (
    term: '추녀',
    gloss: t.hanokPrivyResult4Gloss,
    title: t.hanokPrivyResult4Title,
    body: t.hanokPrivyResult4Body,
  ),
  5 => (
    term: '널빤지',
    gloss: t.hanokPrivyResult5Gloss,
    title: t.hanokPrivyResult5Title,
    body: t.hanokPrivyResult5Body,
  ),
  6 => (
    term: '우진각지붕',
    gloss: t.hanokPrivyResult6Gloss,
    title: t.hanokPrivyResult6Title,
    body: t.hanokPrivyResult6Body,
  ),
  7 => (
    term: '칸막이',
    gloss: t.hanokPrivyResult7Gloss,
    title: t.hanokPrivyResult7Title,
    body: t.hanokPrivyResult7Body,
  ),
  8 => (
    term: '돌쩌귀',
    gloss: t.hanokPrivyResult8Gloss,
    title: t.hanokPrivyResult8Title,
    body: t.hanokPrivyResult8Body,
  ),
  _ => (
    term: '측간',
    gloss: t.hanokPrivyResult9Gloss,
    title: t.hanokPrivyResult9Title,
    body: t.hanokPrivyResult9Body,
  ),
};

(String, String) _anchaeMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokAnchaeMaterial1Title, t.hanokAnchaeMaterial1Body),
  2 => (t.hanokAnchaeMaterial2Title, t.hanokAnchaeMaterial2Body),
  3 => (t.hanokAnchaeMaterial3Title, t.hanokAnchaeMaterial3Body),
  4 => (t.hanokAnchaeMaterial4Title, t.hanokAnchaeMaterial4Body),
  5 => (t.hanokAnchaeMaterial5Title, t.hanokAnchaeMaterial5Body),
  6 => (t.hanokAnchaeMaterial6Title, t.hanokAnchaeMaterial6Body),
  7 => (t.hanokAnchaeMaterial7Title, t.hanokAnchaeMaterial7Body),
  8 => (t.hanokAnchaeMaterial8Title, t.hanokAnchaeMaterial8Body),
  9 => (t.hanokAnchaeMaterial9Title, t.hanokAnchaeMaterial9Body),
  10 => (t.hanokAnchaeMaterial10Title, t.hanokAnchaeMaterial10Body),
  11 => (t.hanokAnchaeMaterial11Title, t.hanokAnchaeMaterial11Body),
  12 => (t.hanokAnchaeMaterial12Title, t.hanokAnchaeMaterial12Body),
  13 => (t.hanokAnchaeMaterial13Title, t.hanokAnchaeMaterial13Body),
  _ => (t.hanokAnchaeMaterial14Title, t.hanokAnchaeMaterial14Body),
};

HanokStageCopy _anchaeResult(AppL10n t, int stage) => switch (stage) {
  1 => (
    term: '여덟 칸',
    gloss: t.hanokAnchaeResult1Gloss,
    title: t.hanokAnchaeResult1Title,
    body: t.hanokAnchaeResult1Body,
  ),
  2 => (
    term: '댓돌',
    gloss: t.hanokAnchaeResult2Gloss,
    title: t.hanokAnchaeResult2Title,
    body: t.hanokAnchaeResult2Body,
  ),
  3 => (
    term: '네모기둥',
    gloss: t.hanokAnchaeResult3Gloss,
    title: t.hanokAnchaeResult3Title,
    body: t.hanokAnchaeResult3Body,
  ),
  4 => (
    term: '대들보',
    gloss: t.hanokAnchaeResult4Gloss,
    title: t.hanokAnchaeResult4Title,
    body: t.hanokAnchaeResult4Body,
  ),
  5 => (
    term: '귀퉁이',
    gloss: t.hanokAnchaeResult5Gloss,
    title: t.hanokAnchaeResult5Title,
    body: t.hanokAnchaeResult5Body,
  ),
  6 => (
    term: '홑처마',
    gloss: t.hanokAnchaeResult6Gloss,
    title: t.hanokAnchaeResult6Title,
    body: t.hanokAnchaeResult6Body,
  ),
  7 => (
    term: '경사',
    gloss: t.hanokAnchaeResult7Gloss,
    title: t.hanokAnchaeResult7Title,
    body: t.hanokAnchaeResult7Body,
  ),
  8 => (
    term: '팔작지붕',
    gloss: t.hanokAnchaeResult8Gloss,
    title: t.hanokAnchaeResult8Title,
    body: t.hanokAnchaeResult8Body,
  ),
  9 => (
    term: '부엌',
    gloss: t.hanokAnchaeResult9Gloss,
    title: t.hanokAnchaeResult9Title,
    body: t.hanokAnchaeResult9Body,
  ),
  10 => (
    term: '다락',
    gloss: t.hanokAnchaeResult10Gloss,
    title: t.hanokAnchaeResult10Title,
    body: t.hanokAnchaeResult10Body,
  ),
  11 => (
    term: '아랫목',
    gloss: t.hanokAnchaeResult11Gloss,
    title: t.hanokAnchaeResult11Title,
    body: t.hanokAnchaeResult11Body,
  ),
  12 => (
    term: '대청',
    gloss: t.hanokAnchaeResult12Gloss,
    title: t.hanokAnchaeResult12Title,
    body: t.hanokAnchaeResult12Body,
  ),
  13 => (
    term: '한지',
    gloss: t.hanokAnchaeResult13Gloss,
    title: t.hanokAnchaeResult13Title,
    body: t.hanokAnchaeResult13Body,
  ),
  _ => (
    term: '안채',
    gloss: t.hanokAnchaeResult14Gloss,
    title: t.hanokAnchaeResult14Title,
    body: t.hanokAnchaeResult14Body,
  ),
};

(String, String) _storeMaterial(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokStoreMaterial1Title, t.hanokStoreMaterial1Body),
  2 => (t.hanokStoreMaterial2Title, t.hanokStoreMaterial2Body),
  3 => (t.hanokStoreMaterial3Title, t.hanokStoreMaterial3Body),
  4 => (t.hanokStoreMaterial4Title, t.hanokStoreMaterial4Body),
  5 => (t.hanokStoreMaterial5Title, t.hanokStoreMaterial5Body),
  6 => (t.hanokStoreMaterial6Title, t.hanokStoreMaterial6Body),
  7 => (t.hanokStoreMaterial7Title, t.hanokStoreMaterial7Body),
  8 => (t.hanokStoreMaterial8Title, t.hanokStoreMaterial8Body),
  9 => (t.hanokStoreMaterial9Title, t.hanokStoreMaterial9Body),
  10 => (t.hanokStoreMaterial10Title, t.hanokStoreMaterial10Body),
  _ => (t.hanokStoreMaterial11Title, t.hanokStoreMaterial11Body),
};

HanokStageCopy _storeResult(AppL10n t, int stage) => switch (stage) {
  1 => (
    term: '네 칸',
    gloss: t.hanokStoreResult1Gloss,
    title: t.hanokStoreResult1Title,
    body: t.hanokStoreResult1Body,
  ),
  2 => (
    term: '막돌',
    gloss: t.hanokStoreResult2Gloss,
    title: t.hanokStoreResult2Title,
    body: t.hanokStoreResult2Body,
  ),
  3 => (
    term: '기둥',
    gloss: t.hanokStoreResult3Gloss,
    title: t.hanokStoreResult3Title,
    body: t.hanokStoreResult3Body,
  ),
  4 => (
    term: '보',
    gloss: t.hanokStoreResult4Gloss,
    title: t.hanokStoreResult4Title,
    body: t.hanokStoreResult4Body,
  ),
  5 => (
    term: '맞배지붕',
    gloss: t.hanokStoreResult5Gloss,
    title: t.hanokStoreResult5Title,
    body: t.hanokStoreResult5Body,
  ),
  6 => (
    term: '지붕',
    gloss: t.hanokStoreResult6Gloss,
    title: t.hanokStoreResult6Title,
    body: t.hanokStoreResult6Body,
  ),
  7 => (
    term: '기왓골',
    gloss: t.hanokStoreResult7Gloss,
    title: t.hanokStoreResult7Title,
    body: t.hanokStoreResult7Body,
  ),
  8 => (
    term: '흙바닥',
    gloss: t.hanokStoreResult8Gloss,
    title: t.hanokStoreResult8Title,
    body: t.hanokStoreResult8Body,
  ),
  9 => (
    term: '판벽',
    gloss: t.hanokStoreResult9Gloss,
    title: t.hanokStoreResult9Title,
    body: t.hanokStoreResult9Body,
  ),
  10 => (
    term: '널문',
    gloss: t.hanokStoreResult10Gloss,
    title: t.hanokStoreResult10Title,
    body: t.hanokStoreResult10Body,
  ),
  _ => (
    term: '안채곳간채',
    gloss: t.hanokStoreResult11Gloss,
    title: t.hanokStoreResult11Title,
    body: t.hanokStoreResult11Body,
  ),
};
