/// 4지선다 오답(distractor) 선별 (순수 Dart, 2026-08-13 테스터 피드백 ④
/// + 2026-08-14 Jin 제안: **그 장에서 배운 단어를 보기로**).
///
/// 기존에는 같은 레벨 풀에서 **순수 랜덤** 3개를 뽑아, 주제만 봐도 오답을
/// 배제할 수 있었다 — "잘 지냈어요?"의 보기에 Tee·Wochenende 가 나오면
/// 명백히 아니니까. 이제 **같은 팩(그 장에서 방금 배운 단어들)**을 최우선으로
/// 채워, 보기 전부가 이번 장의 이웃 단어가 되게 한다 — 헷갈리는 만큼 방금
/// 배운 단어의 복습도 된다. 그 다음이 품사·레벨 근접성.
library;

import 'dart:math' as math;

/// 오답 후보 — 화면 표시 언어 기준으로 미리 평탄화한 값.
/// (Vocab 은 `translationFor(lang)`/`posFor(lang)` 로, 커스텀팩 단어는
/// posDe/level '' 로 만든다 — 빈 값은 계층에서 자연 강등된다.)
class DistractorCandidate {
  /// 안정 키 (한국어 표제어) — 정답 자신 제외용.
  final String id;

  /// 표시 언어의 뜻 (선택지에 그대로 노출).
  final String translation;

  /// 표시 언어의 품사 라벨. '' 허용.
  final String pos;

  /// 'A1'…'B2'. 커스텀 단어는 ''.
  final String level;

  /// 소속 팩 id (`pack_id`) — "그 장에서 배운 단어" 최우선 계층용. '' 허용
  /// (커스텀팩·구 화면은 팩 개념이 없어 자연 강등).
  final String pack;

  const DistractorCandidate({
    required this.id,
    required this.translation,
    this.pos = '',
    this.level = '',
    this.pack = '',
  });
}

// The bare Korean prompt does not specify which shared sense is intended.
// Apply authored exclusions to bundled packs. Custom packs may define their
// own senses, for example 달 as "moon" instead of "month".
const _overlappingHeadwords = [
  {'다이어트', '식단'},
  {'돕다', '도와주다'},
  {'처음 뵙겠습니다', '만나서 반가워요'},
  {'천만에요', '별말씀을요'},
  {'무엇', '뭐'},
  {'그러면', '그럼'},
  {'그래서', '그러니까'},
  {'그런데', '그렇지만'},
  {'있다', '가지다'},
  {'생각', '의견'},
  {'요금', '수수료'},
  {'제시하다', '발표하다'},
  {'청소하다', '닦다', '씻다'},
  {'공부하다', '배우다'},
  {'생일', '생신'},
  {'드시다', '잡수시다'},
  {'무슨', '어떤'},
  {'달', '월'},
  {'후', '나중'},
  {'죄송합니다', '미안해요'},
  {'감사합니다', '고마워요'},
  {'안녕하세요', '여보세요'},
  {'그쪽', '저쪽'},
  {'놀다', '치다'},
  {'굵다', '뚱뚱하다'},
  {'번', '호'},
  {'말씀', '말'},
  {'핵심', '본질'},
  {'낮', '날'},
  {'소고기', '쇠고기'},
  {'가격', '값'},
  {'화이팅', '파이팅'},
  {'메뉴', '메뉴판', '차림표'},
  {'가져가다', '데려가다'},
  {'가져오다', '데려오다'},
  {'지하철', '전철'},
  {'그거', '그것'},
  {'저거', '저것'},
  {'교차로', '사거리'},
  {'온도', '기온'},
  {'이의 제기', '불복'},
  {'단톡방', '가족 단톡'},
  {'봉사 확인서', '입증'},
  {'일요일', '주일'},
];

String _normalizedLabel(String label) =>
    label.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// Separate listed meanings while preserving information such as "(for a
// male speaker)" and commas or slashes inside such qualifiers.
Set<String> _meanings(String label) {
  final terms = <String>{};
  // Keep German gender endings such as "Lehrer/in" in a single meaning.
  label = label.replaceAllMapped(
    RegExp(r'/(?:-?in(?:nen)?|r|e|n)(?=[ ,;/()]|$)'),
    (match) => match[0]!.replaceFirst('/', '∕'),
  );
  var start = 0;
  var depth = 0;
  for (var i = 0; i <= label.length; i++) {
    final ch = i < label.length ? label[i] : '';
    if (ch.isEmpty || (depth == 0 && '/;,'.contains(ch))) {
      final term = label.substring(start, i).trim();
      if (term.isNotEmpty) terms.add(term);
      start = i + 1;
    } else if (ch == '(') {
      depth++;
    } else if (ch == ')' && depth > 0) {
      depth--;
    }
  }
  return terms;
}

/// Prepare the displayed target once when checking a board or candidate pool.
bool Function(DistractorCandidate) translationContrastFor(
  DistractorCandidate target,
) {
  final targetMeanings = _meanings(_normalizedLabel(target.translation));
  final excludedHeadwords = {
    target.id,
    if (target.pack.isNotEmpty)
      for (final group in _overlappingHeadwords)
        if (group.contains(target.id)) ...group,
  };
  return (candidate) {
    final label = _normalizedLabel(candidate.translation);
    return label.isNotEmpty &&
        !excludedHeadwords.contains(candidate.id) &&
        !_meanings(label).any(targetMeanings.contains);
  };
}

/// [target] 의 뜻과 함께 보여줄 오답 [count]개 (표시 언어 번역 문자열).
///
/// 계층 폴백 — 위 계층부터 채우고 모자라면 아래로:
///   ⓪ 같은 팩 ∧ 같은 품사   ← 그 장에서 배운 단어 (2026-08-14 Jin 제안)
///   ① 같은 팩
///   ② 품사 있음 ∧ 같은 품사 ∧ 같은 레벨
///   ③ 품사 있음 ∧ 같은 품사 (레벨 무관)
///   ④ 같은 레벨 (품사 무관)
///   ⑤ 나머지 전부
/// 일반 팩(8~13단어)에서는 ⓪·①이 3개를 다 채우므로 보기 전원이 이번 장의
/// 이웃 단어가 된다. 각 계층 안에서는 [rng] 로 셔플. 정답과 같은 단어/같은
/// 번역은 제외하고 번역 문자열 기준으로 중복 제거. 풀이 작으면 [count] 미만을
/// 반환한다 (호출 측 UI 는 선택지 개수만큼 렌더).
List<String> buildTranslationDistractors({
  required DistractorCandidate target,
  required List<DistractorCandidate> pool,
  required math.Random rng,
  int count = 3,
}) {
  final canContrast = translationContrastFor(target);
  final targetPos = target.pos.trim();
  final targetLevel = target.level.trim();
  final targetPack = target.pack.trim();
  bool samePos(DistractorCandidate c) =>
      targetPos.isNotEmpty && c.pos.trim() == targetPos;
  bool sameLevel(DistractorCandidate c) =>
      targetLevel.isNotEmpty && c.level.trim() == targetLevel;
  bool samePack(DistractorCandidate c) =>
      targetPack.isNotEmpty && c.pack.trim() == targetPack;

  final tiers = <List<DistractorCandidate>>[[], [], [], [], [], []];
  for (final c in pool) {
    if (!canContrast(c)) continue;
    final int tier;
    if (samePack(c) && samePos(c)) {
      tier = 0;
    } else if (samePack(c)) {
      tier = 1;
    } else if (samePos(c) && sameLevel(c)) {
      tier = 2;
    } else if (samePos(c)) {
      tier = 3;
    } else if (sameLevel(c)) {
      tier = 4;
    } else {
      tier = 5;
    }
    tiers[tier].add(c);
  }

  final out = <String>[];
  final seen = {_normalizedLabel(target.translation)};
  for (final tier in tiers) {
    if (out.length >= count) break;
    tier.shuffle(rng);
    for (final c in tier) {
      if (!seen.add(_normalizedLabel(c.translation))) continue;
      out.add(c.translation.trim());
      if (out.length >= count) break;
    }
  }
  return out;
}
