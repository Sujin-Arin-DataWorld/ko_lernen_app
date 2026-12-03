import '../../services/haptic_service.dart';
import 'dart:async';
import '../../services/custom_pack_service.dart';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'deck_action_bar.dart';
import 'deck_coach.dart';
import 'like_burst.dart';
import 'pressable.dart';
import 'tokens.dart';

/// 카드 전환 물리 경로. `legacy` 가 기본 — 화면이 명시적으로 옵트인해야
/// `snap` 이 켜진다(검수#1 롤백 경로).
enum FeedPhysics { legacy, snap }

/// Vertical content feed. Replaces the four-way Tinder deck on live screens.
///
/// - Vertical fling handles judgments; horizontal drags are ignored unless a
///   screen explicitly opts into judgment-free card browsing.
/// - Unrevealed vertical fling = [onSkip] if present, else flip hint.
/// - Revealed vertical fling = [onNext] (know / got-it).
/// - Double-tap / ♡ = [onLike] (not bookmark).
/// - Bookmark / `?` / share are icon stamps, not circular Tinder chrome.
class SoriContentFeed extends StatefulWidget {
  const SoriContentFeed({
    super.key,
    required this.child,
    this.underlay,
    this.topAccessory, // NEW
    this.flipHintTrigger,
    this.judgmentsEnabled = true,
    this.onBlockedJudgment,
    this.onNext,
    this.onPrevious,
    this.onBrowseNext,
    this.onBrowsePrevious,
    this.onHard,
    this.onSkip,
    this.onLike,
    this.onBookmark,
    this.onShare,
    this.onFlip,
    this.liked = false,
    this.bookmarked = false,
    this.bookmarkKey,
    this.bookmarkUnitId = '',
    this.showLike = true,
    this.showBookmark = true,
    this.showShare = true,
    this.showFlip = true,
    this.skipEnabled = true,
    this.knowLabel,
    this.hardLabel,
    this.skipLabel,
    this.flipLabel,
    this.likeLabel,
    this.shareLabel,
    this.bookmarkLabel,
    this.physics = FeedPhysics.legacy,
    this.actionBuilder,
  });

  final Widget child;
  final Widget? underlay;

  /// 카드 좌상단에 얹는 보조 컨트롤 — `SoriSpeechIndicator` 전용 자리.
  /// 배경 더블탭 Listener 의 **형제**로 얹히므로 이 위젯을 탭해도 좋아요
  /// 더블탭 카운터가 같이 올라가지 않는다(검수#13①).
  final Widget? topAccessory;
  final ValueNotifier<int>? flipHintTrigger;
  final bool judgmentsEnabled;
  final VoidCallback? onBlockedJudgment;

  /// Know / got-it after flip. Also the public hook tests call directly.
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  /// Optional horizontal card browsing; it never records a judgment.
  final VoidCallback? onBrowseNext;
  final VoidCallback? onBrowsePrevious;
  final VoidCallback? onHard;
  final VoidCallback? onSkip;
  final VoidCallback? onLike;
  final VoidCallback? onBookmark;
  final VoidCallback? onShare;
  final VoidCallback? onFlip;

  final bool liked;
  final bool bookmarked;

  /// 담김 여부를 스스로 판정할 한국어 키. 주면 [bookmarked] 없이도
  /// 저장소 변경에 맞춰 아이콘이 채워진다 — 화면이 setState 를 잊어도 된다.
  final String? bookmarkKey;
  final String bookmarkUnitId;
  final bool showLike;
  final bool showBookmark;
  final bool showShare;
  final bool showFlip;
  final bool skipEnabled;

  final String? knowLabel;
  final String? hardLabel;
  final String? skipLabel;
  final String? flipLabel;
  final String? likeLabel;
  final String? shareLabel;
  final String? bookmarkLabel;

  /// 카드 전환 물리. **기본 legacy**(기존 0.35 감쇠+즉시 리셋) — `snap`은
  /// 화면 단위로 옵트인한다(검수#1). legacy 삭제는 W5 실기기 QA 통과 후
  /// 별도 PR.
  final FeedPhysics physics;

  /// Optional activity-specific controls. Gesture and like handling remains
  /// owned by the feed; callers must apply the same judgment gate to controls.
  final WidgetBuilder? actionBuilder;

  @override
  State<SoriContentFeed> createState() => _SoriContentFeedState();
}

class _SoriContentFeedState extends State<SoriContentFeed>
    with SingleTickerProviderStateMixin {
  // 판정 커밋 임계값. 2026-08-19 에 64/700 에서 올렸다.
  //
  // 왜: 세로 드래그를 감지하는 GestureDetector 가 카드 전체를 덮고 있어서,
  // 카드 위 스피커 버튼(48dp)을 누른 채 엄지가 조금만 밀려도 드래그가
  // 아레나에서 탭을 이기고 `onNext` 가 커밋됐다 — 즉 "다시 듣기" 를 누르려다
  // 그 항목이 **앎 처리되고 다음으로 넘어간다**. 64px 은 버튼을 누르는 손의
  // 자연스러운 흔들림 범위 안이다.
  static const double _commitPx = 88;
  static const double _commitVelocity = 850;
  static const double _snapOverscrollCap = _commitPx + 48; // 검수#1 오버스크롤 핸드오프

  double _dy = 0;
  double _dx = 0;
  int _tapCount = 0;
  Timer? _tapReset;
  Timer? _burstHide;
  bool _burst = false;
  late final AnimationController _snapCtrl;
  Tween<double>? _snapTween;

  @override
  void initState() {
    super.initState();
    _snapCtrl = AnimationController(vsync: this)
      ..addListener(() {
        final tween = _snapTween;
        if (tween != null) setState(() => _dy = tween.evaluate(_snapCtrl));
      });
  }

  @override
  void dispose() {
    _tapReset?.cancel();
    _burstHide?.cancel();
    _snapCtrl.dispose();
    super.dispose();
  }

  void _springBack() {
    if (!mounted) {
      return;
    }
    setState(() => _dy = 0);
  }

  void _fireLike() {
    widget.onLike?.call();
    if (SoriMotion.reduceMotion(context)) {
      return;
    }
    _burstHide?.cancel();
    setState(() => _burst = true);
    _burstHide = Timer(const Duration(milliseconds: 420), () {
      if (mounted) {
        setState(() => _burst = false);
      }
    });
  }

  void _onPointerUp(PointerUpEvent event) {
    _tapCount += 1;
    if (_tapCount >= 2) {
      _tapCount = 0;
      _tapReset?.cancel();
      _fireLike();
      return;
    }
    _tapReset?.cancel();
    _tapReset = Timer(const Duration(milliseconds: 280), () {
      _tapCount = 0;
    });
  }

  bool get _canFling {
    if (widget.judgmentsEnabled) {
      return widget.onNext != null ||
          widget.onPrevious != null ||
          (widget.onSkip != null && widget.skipEnabled);
    }
    return widget.onSkip != null && widget.skipEnabled;
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (!_canFling) {
      return;
    }
    final next = _dy + details.delta.dy;
    if (widget.physics == FeedPhysics.snap) {
      // 갈 곳이 없는 방향으로 더 당겨도 88+48px 에서 단단하게 멈춘다 —
      // 안쪽 스크롤 가능한 콘텐츠가 있다면 그 지점부터는 이 제스처가
      // 더는 화면을 끌지 않으므로 사실상 안쪽 제스처에 양보한다(검수#1).
      final hasNext = next < 0
          ? widget.onNext != null
          : widget.onPrevious != null;
      final cap = hasNext ? double.infinity : _snapOverscrollCap;
      setState(() => _dy = next.clamp(-cap, cap));
      return;
    }
    setState(() => _dy = next);
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (widget.physics == FeedPhysics.snap && _snapCtrl.isAnimating) {
      // 스냅 퇴장 애니메이션이 아직 재생 중인데 또 다른 드래그가 끝났다
      // (빠른 연속 플링) — 재진입을 허용하면 같은 컨트롤러가 중간에
      // 재시작돼 콜백/햅틱이 중복 발화할 수 있다(리뷰 Minor, 저비용
      // 방어 가드). legacy 는 `_snapCtrl` 을 절대 애니메이션시키지 않으므로
      // (`_commit` 의 legacy 분기는 `forward()` 를 호출하지 않는다)
      // `_snapCtrl.isAnimating` 은 legacy 물리에서 항상 false — 이 가드는
      // legacy 동작에 전혀 영향을 주지 않는다.
      return;
    }
    final velocity = details.velocity.pixelsPerSecond.dy;
    final committed = _dy.abs() > _commitPx || velocity.abs() > _commitVelocity;
    if (!committed) {
      _springBack();
      return;
    }
    HapticService.selectionClick();
    if (!widget.judgmentsEnabled) {
      if (widget.onSkip != null && widget.skipEnabled) {
        _commit(velocity, widget.onSkip!);
      } else {
        widget.onBlockedJudgment?.call();
        _springBack();
      }
      return;
    }
    if (_dy < 0 || velocity < 0) {
      _commit(velocity, widget.onNext);
    } else if (widget.onPrevious != null) {
      _commit(velocity, widget.onPrevious);
    } else if (widget.onSkip != null && widget.skipEnabled) {
      _commit(velocity, widget.onSkip);
    } else {
      _commit(velocity, widget.onNext);
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final goNext = _dx < -64 || velocity < -650;
    final goPrevious = _dx > 64 || velocity > 650;
    _dx = 0;
    if (goNext) {
      widget.onBrowseNext?.call();
    } else if (goPrevious) {
      widget.onBrowsePrevious?.call();
    }
  }

  /// legacy: 기존과 100% 동일 — 콜백 실행 후 즉시 `_dy=0`(텔레포트).
  /// snap: `AnimationController`로 120-220ms 스냅 아웃 후 콜백, 리듀스모션은
  /// legacy와 동일하게 즉시 전환(검수 요구 "reduce-motion 즉시 전환").
  void _commit(double velocity, VoidCallback? action) {
    if (widget.physics == FeedPhysics.legacy ||
        SoriMotion.reduceMotion(context)) {
      action?.call();
      _springBack();
      return;
    }
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final direction = _dy < 0 ? -1.0 : 1.0;
    final exitOffset = direction * viewportHeight;
    final speed = velocity.abs().clamp(_commitVelocity, 3000.0);
    final t = (speed - _commitVelocity) / (3000.0 - _commitVelocity);
    final minMs = SoriMotion.deckExitMin.inMilliseconds;
    final maxMs = SoriMotion.deckExitMax.inMilliseconds;
    _snapCtrl.duration = Duration(
      milliseconds: (maxMs - (maxMs - minMs) * t).round(),
    );
    _snapTween = Tween<double>(begin: _dy, end: exitOffset);
    _snapCtrl.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      action?.call();
      _snapTween = null;
      // _snapCtrl 자체도 0 으로 되돌린다 — .forward() 는 1.0 에서 끝나므로,
      // 값을 안 지우면 다음 build() 의 underlayOpacity 가 그 잔여 1.0 을
      // 계속 읽어 언더레이가 완전 불투명(1.0)에 고정된 채 다음 완전한
      // 드래그 커밋 전까지 안 풀린다(리뷰 Important).
      setState(() {
        _dy = 0;
        _snapCtrl.value = 0;
      });
    });
  }

  VoidCallback? _gated(VoidCallback? action) {
    if (action == null) {
      return null;
    }
    if (widget.judgmentsEnabled) {
      return action;
    }
    return widget.onBlockedJudgment;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final reduce = SoriMotion.reduceMotion(context);
    final offset = reduce
        ? 0.0
        : widget.physics == FeedPhysics.snap
        ? _dy // 1:1 추적 — 감쇠 없음
        : _dy * 0.35; // legacy 그대로
    final underlayOpacity = widget.physics == FeedPhysics.snap && !reduce
        ? (0.18 + 0.82 * _snapCtrl.value)
        : 0.18;
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (widget.underlay != null)
                // The next card is a visual preview. Its word and controls
                // become accessible only when it is promoted to the current card.
                ExcludeSemantics(
                  child: Opacity(
                    opacity: underlayOpacity,
                    child: widget.underlay,
                  ),
                ),
              // 카드 배경 — 더블탭(좋아요)+세로 드래그 판정은 이 레이어
              // 하나뿐이다. topAccessory(스피치 인디케이터)는 이 아래
              // Stack 형제로 얹히므로, 그 작은 사각형을 탭하면 Flutter
              // 히트테스트가 거기서 멈추고 이 Listener 는 그 포인터를
              // 아예 보지 않는다(검수#13①).
              Listener(
                onPointerUp: _onPointerUp,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onVerticalDragUpdate: _onVerticalDragUpdate,
                  onVerticalDragEnd: _onVerticalDragEnd,
                  onHorizontalDragUpdate:
                      widget.onBrowseNext == null &&
                          widget.onBrowsePrevious == null
                      ? null
                      : (details) => _dx += details.delta.dx,
                  onHorizontalDragEnd:
                      widget.onBrowseNext == null &&
                          widget.onBrowsePrevious == null
                      ? null
                      : _onHorizontalDragEnd,
                  onHorizontalDragCancel:
                      widget.onBrowseNext == null &&
                          widget.onBrowsePrevious == null
                      ? null
                      : () => _dx = 0,
                  child: Transform.translate(
                    offset: Offset(0, offset),
                    child: widget.child,
                  ),
                ),
              ),
              if (widget.topAccessory != null)
                Positioned(
                  top: Spacing.sm,
                  left: Spacing.sm,
                  child: widget.topAccessory!,
                ),
              if (widget.flipHintTrigger != null)
                Positioned(
                  top: Spacing.sm,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SoriDeckFlipHint(trigger: widget.flipHintTrigger!),
                  ),
                ),
              // 지시서 1.24 룰링: 카드에 좋아요 버튼은 없다 — 더블탭으로만
              // 찜한다. liked 일 때만 우상단에 비대화형 배지로 보여준다.
              if (widget.liked)
                Positioned(
                  top: Spacing.sm,
                  right: Spacing.sm,
                  child: Semantics(
                    // 이 카드를 감싸는 상위 위젯이 나중에 라벨 있는 Semantics
                    // 컨테이너를 두르더라도 이 배지 라벨이 거기 병합돼
                    // 묻히지 않도록 독립 노드를 강제한다.
                    container: true,
                    label: t.contentActionLikeLiked,
                    child: const Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color: SoriColors.like,
                    ),
                  ),
                ),
              Center(child: SoriLikeBurst(visible: _burst)),
            ],
          ),
        ),
        if (widget.actionBuilder case final builder?)
          builder(context)
        else
          SoriContentActions(
            onFlip: widget.onFlip,
            onShare: widget.onShare,
            onLike: widget.showLike ? _fireLike : null,
            onBookmark: widget.onBookmark,
            onKnow: _gated(widget.onNext),
            onHard: _gated(widget.onHard),
            onSkip: widget.skipEnabled ? widget.onSkip : null,
            liked: widget.liked,
            bookmarked: widget.bookmarked,
            bookmarkKey: widget.bookmarkKey,
            bookmarkUnitId: widget.bookmarkUnitId,
            showFlip: widget.showFlip,
            showShare: widget.showShare,
            showLike: widget.showLike,
            showBookmark: widget.showBookmark,
            judgmentsEnabled: widget.judgmentsEnabled,
            flipLabel: widget.flipLabel ?? t.contentActionFlip,
            shareLabel: widget.shareLabel ?? t.contentActionShare,
            likeLabel: widget.likeLabel ?? t.contentActionLike,
            bookmarkLabel: widget.bookmarkLabel ?? t.contentActionBookmark,
            knowLabel: widget.knowLabel,
            hardLabel: widget.hardLabel,
            skipLabel: widget.skipLabel,
          ),
      ],
    );
  }
}

/// Stamp row (`?` · share · ♡ · bookmark) plus optional SRS text actions.
class SoriContentActions extends StatelessWidget {
  const SoriContentActions({
    super.key,
    this.onFlip,
    this.onShare,
    this.onLike,
    this.onBookmark,
    this.onKnow,
    this.onHard,
    this.onSkip,
    this.liked = false,
    this.bookmarked = false,
    this.bookmarkKey,
    this.bookmarkUnitId = '',
    this.showFlip = true,
    this.showShare = true,
    this.showLike = true,
    this.showBookmark = true,
    this.judgmentsEnabled = true,
    required this.flipLabel,
    required this.shareLabel,
    required this.likeLabel,
    required this.bookmarkLabel,
    this.knowLabel,
    this.hardLabel,
    this.skipLabel,
  });

  final VoidCallback? onFlip;
  final VoidCallback? onShare;
  final VoidCallback? onLike;
  final VoidCallback? onBookmark;
  final VoidCallback? onKnow;
  final VoidCallback? onHard;
  final VoidCallback? onSkip;
  final bool liked;
  final bool bookmarked;

  /// 담김 여부를 스스로 판정할 한국어 키. 주면 [bookmarked] 없이도
  /// 저장소 변경에 맞춰 아이콘이 채워진다 — 화면이 setState 를 잊어도 된다.
  final String? bookmarkKey;
  final String bookmarkUnitId;
  final bool showFlip;
  final bool showShare;
  final bool showLike;
  final bool showBookmark;
  final bool judgmentsEnabled;
  final String flipLabel;
  final String shareLabel;
  final String likeLabel;
  final String bookmarkLabel;
  final String? knowLabel;
  final String? hardLabel;
  final String? skipLabel;

  @override
  Widget build(BuildContext context) {
    final tt = SoriTextTheme.of(context);
    final s = SoriSurfaces.of(context);
    final visibleSkip = skipLabel != null && onSkip != null;
    final showJudgments = knowLabel != null || hardLabel != null || visibleSkip;
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Column(
        key: const ValueKey('deck-action-bar'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (showFlip)
                _Stamp(
                  name: 'flip',
                  label: flipLabel,
                  icon: Icons.question_mark_rounded,
                  color: SoriColors.contentCta,
                  onTap: onFlip,
                ),
              if (showShare)
                _Stamp(
                  name: 'share',
                  label: shareLabel,
                  icon: Icons.ios_share_rounded,
                  color: SoriColors.contentCta,
                  onTap: onShare,
                ),
              // 지시서 1.24 룰링: 하트 버튼은 스탬프 행에서 제거됐다 — 좋아요는
              // 더블탭 전용이고, liked 상태는 SoriContentFeed 의 카드
              // 우상단 배지가 대신 알린다. onLike/showLike/liked/likeLabel
              // 은 호출자 변경을 최소화하려고 API 자체는 남겨둔다.
              if (showBookmark)
                // 담긴 상태는 저장소가 직접 말한다. 예전에는 저장 성공을
                // 스낵바로 알렸는데 그게 안 사라졌다 — 알림을 없앤 자리를
                // 채워지는 아이콘이 대신한다.
                ValueListenableBuilder<int>(
                  valueListenable: CustomPackService.revision,
                  builder: (context, _, __) {
                    final key = bookmarkKey;
                    final saved =
                        bookmarked ||
                        (key != null && CustomPackService.containsKorean(key, sourceUnitId: bookmarkUnitId));
                    final t = AppL10n.of(context);
                    return _Stamp(
                      name: 'save',
                      label: bookmarkLabel,
                      value: saved
                          ? t.contentActionBookmarkSaved
                          : t.contentActionBookmarkUnsaved,
                      icon: saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: s.text,
                      onTap: onBookmark,
                    );
                  },
                ),
            ],
          ),
          if (showJudgments) ...[
            const SizedBox(height: Spacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final actions = <Widget>[
                  if (hardLabel != null)
                    _TextAction(
                      name: 'dontknow',
                      label: hardLabel!,
                      style: tt.meta.copyWith(
                        color: judgmentsEnabled ? SoriColors.accent : s.textDim,
                      ),
                      onTap: onHard,
                      dimmed: !judgmentsEnabled,
                    ),
                  if (visibleSkip)
                    _TextAction(
                      name: 'skip',
                      label: skipLabel!,
                      style: tt.meta,
                      onTap: onSkip,
                    ),
                  if (knowLabel != null)
                    _TextAction(
                      name: 'know',
                      label: knowLabel!,
                      style: tt.meta.copyWith(
                        color: judgmentsEnabled
                            ? SoriColors.contentCta
                            : s.textDim,
                        fontWeight: FontWeight.w700,
                      ),
                      onTap: onKnow,
                      dimmed: !judgmentsEnabled,
                    ),
                ];
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final stackActions =
                    textScale >= 1.6 ||
                    constraints.maxWidth < SoriBreakpoints.contentActionStack;
                if (stackActions) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < actions.length; index++) ...[
                        actions[index],
                        if (index != actions.length - 1)
                          const SizedBox(height: Spacing.xs),
                      ],
                    ],
                  );
                }
                return Row(
                  children: [
                    for (final action in actions) Expanded(child: action),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.name,
    required this.label,
    this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String name;
  final String label;

  /// 상태별 안내(예: 담김/안 담김, 좋아요/안 좋아요). null 이면 라벨만
  /// 읽힌다 — flip/share 는 지금까지처럼 상태 없이 동작명만. 북마크·좋아요는
  /// 값을 넘겨 상태를 함께 읽어준다(북마크: 지시서 1.24 검수 finding #1.
  /// 좋아요는 그때 비대칭으로 남았다가 접근성 후속수정으로 마저 맞춘다 —
  /// 전엔 좋아요 라벨만으로 스크린 리더가 찜/안 찜을 구분 못 했다).
  final String? value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        value: value,
        onTap: onTap,
        child: ExcludeSemantics(
          child: SoriPressable(
            onTap: onTap,
            haptic: SoriHaptic.selection,
            child: Container(
              key: deckActionKey(name),
              width: 48,
              height: 48,
              alignment: Alignment.center,
              child: Icon(icon, size: 22, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.name,
    required this.label,
    required this.style,
    required this.onTap,
    this.dimmed = false,
  });

  final String name;
  final String label;
  final TextStyle style;
  final VoidCallback? onTap;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SoriPressable(
          onTap: onTap,
          haptic: SoriHaptic.selection,
          child: ConstrainedBox(
            key: deckActionKey(name),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
            child: Opacity(
              opacity: dimmed ? 0.38 : 1,
              child: Center(
                child: Text(label, style: style, textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
