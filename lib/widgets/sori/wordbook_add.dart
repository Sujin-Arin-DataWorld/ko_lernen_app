import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/study_library/study_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/book_page.dart';
import '../../services/analytics_service.dart';
import '../../services/custom_pack_service.dart';
import '../../services/storage_service.dart';
import 'spotlight_coach.dart';
import 'toast.dart';
import 'tokens.dart';

/// 전역 "단어장에 담기" 흐름. 단어를 빠른저장 팩에 넣는다.
///
/// **성공은 알리지 않는다.** 아이콘이 차오르는 것이 곧 확인이다 — 하트와
/// 같은 방식이다. 예전에는 성공마다 스낵바를 띄웠는데 그게 안 사라졌다:
/// `hideCurrentSnackBar()` 는 ~250ms 역방향 애니메이션을 시작할 뿐이고
/// 항목은 dismissed 에서야 큐에서 빠지므로, 곧이어 부른 `showSnackBar` 는
/// 교체가 아니라 **큐잉**이 된다. 연타하면 사슬처럼 쌓이고, 모달 시트가
/// 떠 있으면 자동 소멸 타이머가 아예 안 걸려 영영 남는다
/// (Jin 2026-08-19: "added ...to your word list가 안사라져").
///
/// 실패만 [soriToast] 로 한 번 말한다 — 조용히 삼키면 담긴 줄 알게 된다.
Future<WordbookAddResult> addToWordbook(
  BuildContext context, {
  required String korean,
  required String translationDe,
  String translationEn = '',
  String translationLanguage = 'de',
  String romanization = '',
  String posDe = '',
  String exampleKorean = '',
  String exampleDe = '',
  String exampleEn = '',
  String definitionKo = '',
  String sourceUnitId = '',
  String audioVoice = 'auto',
  String source = 'manual',
}) {
  final t = AppL10n.of(context);
  return _addToWordbook(
    t: t,
    onFailure: () {
      if (context.mounted) soriToast(context, t.wbAddFailed);
    },
    korean: korean,
    translationDe: translationDe,
    translationEn: translationEn,
    translationLanguage: translationLanguage,
    romanization: romanization,
    posDe: posDe,
    exampleKorean: exampleKorean,
    exampleDe: exampleDe,
    exampleEn: exampleEn,
    definitionKo: definitionKo,
    sourceUnitId: sourceUnitId,
    audioVoice: audioVoice,
    source: source,
  );
}

Future<WordbookAddResult> _addToWordbook({
  required AppL10n t,
  required VoidCallback onFailure,
  required String korean,
  required String translationDe,
  required String translationEn,
  required String translationLanguage,
  required String romanization,
  required String posDe,
  required String exampleKorean,
  required String exampleDe,
  required String exampleEn,
  String exampleLanguage = '',
  String sourceUnitId = '',
  String audioVoice = 'auto',
  required String definitionKo,
  required String source,
}) async {
  final res = await CustomPackService.quickAdd(
    defaultPackName: t.wbQuickPackName,
    word: ExtractedWord.manual(
      korean: korean.trim(),
      translationDe: translationDe.trim(),
      translationEn: translationEn.trim(),
      translationLanguage: translationLanguage,
      romanization: romanization.trim(),
      posDe: posDe.trim(),
      exampleKorean: exampleKorean.trim(),
      exampleDe: exampleDe.trim(),
      exampleEn: exampleEn.trim(),
      exampleLanguage: exampleLanguage,
      definitionKo: definitionKo.trim(),
      sourceUnitId: sourceUnitId,
      audioVoice: audioVoice,
    ),
  );

  if (res == WordbookAddResult.added) {
    Analytics.wordbookAdded(source: source);
  }

  if (res == WordbookAddResult.failed) onFailure();
  return res;
}

/// Saves a non-word item without flattening its public Study Library shape.
///
/// The typed bookmark is the canonical user-facing save. The existing quick
/// CustomPack write remains as a compatibility mirror so vocabulary games and
/// legacy word-pack flows keep working. The mirror is attempted only after the
/// canonical write succeeds; a corrupt or future-version typed store therefore
/// cannot silently create another fake word.
Future<WordbookAddResult> addTypedBookmarkWithWordbookMirror(
  BuildContext context, {
  required StudyLibraryItemType itemType,
  required String itemId,
  required String korean,
  required String translationDe,
  String translationEn = '',
  String translationLanguage = 'de',
  String romanization = '',
  String posDe = '',
  String exampleKorean = '',
  String exampleDe = '',
  String exampleEn = '',
  String definitionKo = '',
  String sourceUnitId = '',
  String source = 'manual',
}) async {
  final t = AppL10n.of(context);
  void showFailure() {
    if (context.mounted) soriToast(context, t.wbAddFailed);
  }

  if (itemType == StudyLibraryItemType.word) {
    showFailure();
    return WordbookAddResult.failed;
  }
  final preferredTranslation = translationLanguage == 'en'
      ? (translationEn.trim().isNotEmpty ? translationEn : translationDe)
      : (translationDe.trim().isNotEmpty ? translationDe : translationEn);
  // Typed curriculum callers pass separate literal DE/EN fields. Preserve the
  // language of the selected slot even when the requested slot is absent.
  final preferredLanguage = translationLanguage == 'en'
      ? (translationEn.trim().isNotEmpty ? 'en' : 'de')
      : (translationDe.trim().isNotEmpty ? 'de' : 'en');

  try {
    final mutation = await TypedStudyBookmarkStore.production().upsert(
      TypedStudyBookmark(
        key: StudyItemKey(type: itemType, id: itemId),
        primaryText: korean,
        secondaryText: preferredTranslation,
        secondaryLanguage: preferredLanguage,
        sourceUnitId: sourceUnitId,
      ),
    );
    if (mutation == TypedStudyBookmarkMutationResult.blockedCorrupt ||
        mutation == TypedStudyBookmarkMutationResult.blockedFutureVersion) {
      showFailure();
      return WordbookAddResult.failed;
    }
  } on Object {
    showFailure();
    return WordbookAddResult.failed;
  }

  return _addToWordbook(
    t: t,
    onFailure: showFailure,
    korean: korean,
    translationDe: translationDe,
    translationEn: translationEn,
    translationLanguage: preferredLanguage,
    romanization: romanization,
    posDe: posDe,
    exampleKorean: exampleKorean,
    exampleDe: exampleDe,
    exampleEn: exampleEn,
    exampleLanguage: 'de',
    definitionKo: definitionKo,
    source: source,
  );
}

/// Wiederverwendbarer "Zur Wortliste"-Button (Lesezeichen-Icon).
/// [compact] → reine Icon-Variante (AppBar/Kartenecke).
///
/// 첫 노출 시(세션 1회·`tutWordbookSeen` false) 자기 위치에 스포트라이트
/// 코치마크를 띄워 "북마크로 저장→복습→내 단어카드"를 안내한다. 6개 학습
/// 화면(review·chosung·wordle·vocab_pack·smalltalk·scenario_player) 무수정.
///
/// [itemType]이 `null`이면(기본값) 기존과 동일하게 [addToWordbook] 경로로
/// 저장한다 — 단어만 다루는 모든 기존 호출부는 무수정으로 그대로 동작한다.
/// [itemType]을 주면(예: 문장을 책갈피할 때) 대신
/// [addTypedBookmarkWithWordbookMirror]를 쓴다 — smalltalk_screen.dart의
/// `_savePhrase`가 쓰는 것과 같은 정본 경로다. 저장 성패를 아이콘이
/// 반영하는 [CustomPackService.containsKorean] 판정은 두 경로 모두 같은
/// CustomPack 미러에 쓰므로 그대로 맞다(PR2 리뷰 Important 3-a/3-b).
class AddToWordbookButton extends StatefulWidget {
  final String korean;
  final String translationDe;
  final String translationEn;
  final String translationLanguage;
  final String romanization;
  final String posDe;
  final String exampleKorean;
  final String exampleDe;
  final String exampleEn;
  final bool compact;
  final bool coachEnabled;
  final bool enabled;

  /// null이 아니면 단어가 아닌 타입(예: sentence)으로 typed bookmark 경로에
  /// 저장한다.
  final StudyLibraryItemType? itemType;

  /// [itemType]이 non-null일 때만 쓰인다. null이면 [korean]으로 대체한다.
  final String? itemId;
  final String? sourceUnitId;
  final String audioVoice;
  final String? source;

  /// compact 아이콘 버튼의 접근성 이름/툴팁 override. null이면 기존과
  /// 동일하게 `t.wbAddTooltip`을 쓴다 — 한 화면에 버튼이 여럿일 때(예:
  /// 대사 카드 한 줄마다 하나씩) 줄마다 구분되는 이름을 붙이는 용도
  /// (a11y HIGH, WCAG 4.1.2).
  final String? semanticLabel;

  const AddToWordbookButton({
    super.key,
    required this.korean,
    required this.translationDe,
    this.translationEn = '',
    this.translationLanguage = 'de',
    this.romanization = '',
    this.posDe = '',
    this.exampleKorean = '',
    this.exampleDe = '',
    this.exampleEn = '',
    this.compact = false,
    this.coachEnabled = true,
    this.enabled = true,
    this.itemType,
    this.itemId,
    this.sourceUnitId,
    this.audioVoice = 'auto',
    this.source,
    this.semanticLabel,
  });

  @override
  State<AddToWordbookButton> createState() => _AddToWordbookButtonState();
}

class _AddToWordbookButtonState extends State<AddToWordbookButton> {
  // 세션 내 1회만 — 한 화면에 버튼이 여럿이거나 화면을 옮겨도 첫 1개만 안내.
  static bool _coachShownThisSession = false;
  static int _tutorialResetRevision = Storage.tutorialResetRevision;
  final GlobalKey _coachKey = GlobalKey();

  void _syncTutorialReset() {
    final revision = Storage.tutorialResetRevision;
    if (_tutorialResetRevision != revision) {
      _tutorialResetRevision = revision;
      _coachShownThisSession = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _scheduleCoach();
  }

  @override
  void didUpdateWidget(covariant AddToWordbookButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((!oldWidget.enabled && widget.enabled) ||
        (!oldWidget.coachEnabled && widget.coachEnabled) ||
        (oldWidget.korean.trim().isEmpty && widget.korean.trim().isNotEmpty)) {
      _scheduleCoach();
    }
  }

  void _scheduleCoach() {
    _syncTutorialReset();
    if (!widget.enabled ||
        !widget.coachEnabled ||
        _coachShownThisSession ||
        Storage.tutWordbookSeen) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTutorialReset();
      if (!mounted ||
          !widget.enabled ||
          !widget.coachEnabled ||
          _coachShownThisSession ||
          Storage.tutWordbookSeen ||
          widget.korean.trim().isEmpty) {
        return;
      }
      _coachShownThisSession = true;
      final t = AppL10n.of(context);
      SpotlightCoach.show(
        context,
        steps: [
          SpotlightStep(
            targetKey: _coachKey,
            title: t.wbCoachTitle,
            body: t.wbCoachBody,
            icon: Icons.bookmark_add_outlined,
            cutoutPadding: const EdgeInsets.all(8),
            cutoutRadius: 22,
            shape: ShapeKind.circle,
          ),
        ],
        onComplete: () => Storage.setTutWordbookSeen(),
      );
    });
  }

  Future<WordbookAddResult> _add(BuildContext context) {
    if (!widget.enabled) {
      return Future.value(WordbookAddResult.failed);
    }
    final itemType = widget.itemType;
    if (itemType != null) {
      return addTypedBookmarkWithWordbookMirror(
        context,
        itemType: itemType,
        itemId: widget.itemId ?? widget.korean,
        korean: widget.korean,
        translationDe: widget.translationDe,
        translationEn: widget.translationEn,
        translationLanguage: widget.translationLanguage,
        romanization: widget.romanization,
        posDe: widget.posDe,
        exampleKorean: widget.exampleKorean,
        exampleDe: widget.exampleDe,
        exampleEn: widget.exampleEn,
        sourceUnitId: widget.sourceUnitId ?? '',
        source: widget.source ?? 'manual',
      );
    }
    return addToWordbook(
      context,
      korean: widget.korean,
      translationDe: widget.translationDe,
      translationEn: widget.translationEn,
      translationLanguage: widget.translationLanguage,
      romanization: widget.romanization,
      posDe: widget.posDe,
      exampleKorean: widget.exampleKorean,
      exampleDe: widget.exampleDe,
      exampleEn: widget.exampleEn,
      audioVoice: widget.audioVoice,
      sourceUnitId: widget.source == 'course_word' ? widget.sourceUnitId ?? '' : '',
      source: widget.source ?? 'manual',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final enabled = widget.enabled && widget.korean.trim().isNotEmpty;
    // 담긴 상태를 아이콘이 직접 말한다. 성공 알림을 없앤 자리를 이게 채운다.
    return ValueListenableBuilder<int>(
      valueListenable: CustomPackService.revision,
      builder: (context, _, __) {
        final saved = CustomPackService.containsKorean(widget.korean,
          sourceUnitId: widget.source == 'course_word' ? widget.sourceUnitId ?? '' : '');
        final icon = saved
            ? Icons.bookmark_rounded
            : Icons.bookmark_add_outlined;
        final color = saved ? SoriColors.like : SoriColors.primary;
        if (widget.compact) {
          return IconButton(
            key: _coachKey,
            tooltip: widget.semanticLabel ?? t.wbAddTooltip,
            icon: Icon(icon),
            color: color,
            constraints: const BoxConstraints.tightFor(
              width: Spacing.xxxl,
              height: Spacing.xxxl,
            ),
            onPressed: enabled ? () => unawaited(_add(context)) : null,
          );
        }
        return TextButton.icon(
          key: _coachKey,
          onPressed: enabled ? () => unawaited(_add(context)) : null,
          icon: Icon(icon, size: 18),
          label: Text(t.wbAddTooltip),
          style: TextButton.styleFrom(foregroundColor: color),
        );
      },
    );
  }
}
