# AGENTS.md — ko_lernen_app (Hangul Sori) · 모든 세션의 단일 진입점(SSoT)

## 2026-10-23 기능 보존 및 워크트리 정리 공통 지침

- 한옥 V1/V2 에셋 퇴역과 초기 V3 확인은 [docs/ops/HANOK_LEGACY_RETIREMENT_20261023.md](docs/ops/HANOK_LEGACY_RETIREMENT_20261023.md)를 따른다. 현재 pubspec·공정 카탈로그가 참조하는 V3와 현재 Blender 텍스처·도구는 유지한다. 진도 마이그레이션 코드는 별개로 보존한다.

- 하회탈/탈선비, 보자기·일반 보상, 엽전, 보물·보석상자/자개함, 도깨비 Silben,
  붓 한글·음절 기능은 보존 대상이다. 오래된 워크트리라는 이유로 기능을 폐기하지 않는다.
- 정본 위치·보관 Git 커밋·기준 이력·복원 절차는
  [docs/ops/FEATURE_PRESERVATION.md](docs/ops/FEATURE_PRESERVATION.md)와
  [docs/ops/feature_preservation.json](docs/ops/feature_preservation.json)을 먼저 읽는다.
- 워크트리 전체 유지 대신 기준 Git 커밋과 변경·삭제 목록, 미추적/ignored 원본,
  테스트·에셋·모션 및 연결 정보를 검증하여 보관한다. 텍스트 diff만으로 보존 완료를 선언하지 않는다.
- 삭제 전 원격의 보관 ref와 기준 ref, 파일 해시, 현재 HEAD/변경/ignored 자료,
  활성 세션·프로세스·잠금·안쪽 저장소·연결 폴더를 다시 확인한다.
  새 변경이 있으면 먼저 새 보관본을 만든다. 브랜치·stash·타 세션 WIP는 지우지 않는다.
- 현재 Lernen의 assets 연결 대상인 c-app-integration-20261012, Blender/R12의
  hwalju 텍스처와 warm-stone 도구는 참조 전환과 실제 검증 전까지 유지한다.
  보관 성공은 Flutter 통합·컴파일·실기기·사용자 승인·배포 완료를 뜻하지 않는다.
- 원격 main에는 이 지침이 있어도 기존 워크트리의 AGENTS.md는 오래됐을 수 있다.
  이 범위 작업 전 `git show origin/main:docs/ops/FEATURE_PRESERVATION.md`로 최신 지침을 확인한다.


> **⛔⛔ 어떤 AI 에이전트/환경(Codex · Claude Code · Cursor · Gemini 등)이든, 어떤 세션이든 시작 즉시 이 AGENTS.md를 가장 먼저 (상단 개요·파일맵·규칙 위주로) 읽고 시작한다 — 예외 없음.** 이 파일이 프로젝트의 유일한 단일 진실 원천이다. (구 `CLAUDE.md`·`memory/` 내용은 전부 이 파일로 통합됨. `CLAUDE.md`는 이 파일을 가리키는 포인터일 뿐.)
>
> **⛔⛔ 세션은 시작 즉시 자기 워킹트리를 파고 거기서만 일한다 — 예외 없음 (2026-08-19 확정).**
> Jin 은 앱을 빨리 끝내려고 AI 세션을 여러 개 동시에 돌린다. 세션들이 전부 메인
> 체크아웃(`~/Developer/ko_lernen_app`)에서 작업하면 한 폴더를 여럿이 쓰게 되고,
> 커밋 전 변경은 워킹트리에만 있으므로 **서로의 작업을 조용히 지운다.**
> 2026-08-19 하루에 세 번 터졌다: ① 한 세션의 파일 쓰기가 다른 세션 것을 덮어씀
> ② 한 세션이 브랜치를 갈아타 다른 세션의 HEAD 가 발밑에서 바뀜 ③ `flutter test`
> 실행 중 파일이 갈려 유령 실패 3건. git 은 이걸 막아 주지 않는다.
>
> ```bash
> bash tool/session_worktree.sh <슬러그>   # 예: audio-fix
> cd <출력된 경로>                          # 이후 모든 작업은 여기서만
> ```
> `.claude/settings.json` 의 SessionStart 훅(`tool/check_session_worktree.sh`)이
> 메인 체크아웃에서 시작한 세션을 잡아 경고한다. 훅은 cwd 를 바꿀 수 없으니
> **경고를 보면 반드시 직접 옮겨갈 것.** 메인 체크아웃은 Jin 것이다.
> 끝나면 `git worktree remove <경로>`.
>
> **⛔ 세션 기록 (2026-08-23 교체 — graphify 북엔드):** 변경사항을 수기 문서로
> 적지 않는다. **세션 시작 = `graphify query "<질문>"`, 세션 종료 = `graphify update .`.**
> 이유·이력은 커밋 메시지와 PR 본문이, 구조는 그래프(`graphify-out/`)가 갖는다.
> 다음 세션은 이 파일 + 그래프만 읽는다.
> SESSION_LOG/ARCHIVE와 `.claude/handoffs/`는 과거 검색용 — 자동 로드 금지, 신규 작성 금지.
> **⛔ 커밋/푸시는 Jin이 명시적으로 요청할 때만.** 여러 AI 세션(Codex·Claude 등)이 동시에 돌 수 있으니 본인이 만진 파일만 골라 스테이징.
> **⛔ 개발 환경 = 단일 맥 (2026-08-13 확정).** 모든 개발이 맥 한 대로 통합됐다(Jin이 맥에서 Android 빌드도 가능함을 확인). 아래는 **전부 무효 — 어떤 세션도 이걸 전제로 대기/분담하지 말 것:**
> - ~~"Windows=UI/Android · Mac=데이터/iOS" 기계별 분담~~
> - ~~두 기계 동시 편집을 전제한 "ARB 충돌 최소화 규칙"~~ (기계가 한 대뿐이니 ARB 충돌 자체가 없다)
> - ~~"Windows에서 홈을 재디자인한 뒤 push" 흐름~~ — **Sori Stage가 현재 기본 홈 정본이다.** `79ae4a0c`가 feature gate와 레거시 `HomeScreen`/`WordleScreen`을 제거했으며, 캐릭터가 있는 5탭 Sori Stage 셸을 유지한다. UI/UX 개편 2의 구현 정본은 `docs/HANDOFF_UI_OVERHAUL_2_2026-08-14.md`이다.
> **⛔ 명령어 자율 실행 (승인 대기 생략):** `flutter`, `git`, `python`, `bash` 등 개발/검증에 필요한 모든 터미널 명령(`run_command`)은 **사용자에게 매번 질문하거나 확인 대기하지 않고 즉시 직접 실행**한다. (단, `git commit`/`push`는 Jin의 명시적 요청 시에만 수행)
>
---


> **⛔ 세션 시작 시 이 AGENTS.md(간결)와 graphify 그래프만 읽는다 — 예외 없음.**
> `docs/SESSION_LOG.md`와 `.claude/handoffs/`는 자동으로 읽지 않는다. 전역 운영 원칙은 `~/.claude/CLAUDE.md` 참조.
> **작업 게이트가 열리거나 닫히면** 아래 "현재 진행 중인 작업"만 고친다. 완료 항목은 체크리스트에 남기지 말고 지운다.
> **비주얼 에셋 작업 전** `docs/ASSET_GENERATION_BIBLE.md` **하나만** 읽으면 됨 — 스타일 가이드·디자인 토큰·한옥/장식/도장/스티커/마스코트 프롬프트를 모두 흡수한 자급자족 AI 생성 바이블 (스타일명 **"Faceted Minhwa (모던 면 분할 민화)"**). 일러스트/아이콘/마케팅 자산 신규 제작·이터레이션 시 이 파일을 프롬프트 소스로 사용. (구 `HANGUL_SORI_STYLE_GUIDE.md`·`HANGUL_SORI_DESIGN_TOKENS.md`·`stately-rising-jongga-assets.md`는 상세 레퍼런스로만.)
> **⛔ 정정(2026-08-18): 한옥/장식 계열은 위 문장이 stale하다.** 실제 우선순위는 `docs/assets/STYLE_LOCK.json` **>** `docs/HANOK_ASSET_INVENTORY_2026-08-17.md` **>** BIBLE — BIBLE §1.3 팔레트는 실측보다 밝고, §3.5는 마당 전용 규약이라 실내(F-A)엔 안 맞는다. 리더: `tool/style_lock.py`.
> **⛔ 정정(2026-08-30): 정물 카드 계열**(packs·activities·listening 의 800×600 카드
> 일러스트)도 위 'BIBLE 하나만' 문장이 stale하다. 이 계열의 우선순위는
> `docs/LISTENING_CARD_RECIPE.md`(생성 절차 정본) > `docs/assets/STYLE_LOCK.json`
> families `F-E-cards`(실측 불변값·픽셀 게이트 `tool/check_card_style.py`) > BIBLE 이다.
> BIBLE §1.2-3 '면 안에 그라데이션 없음'을 이 계열에 적용하면 평면 벡터가 나온다
> (2026-08-30 C1/C2 23장 전량 폐기 실측). 새 프롬프트를 쓰지 말고 RECIPE 고정
> 프롬프트에서 {SUBJECT}만 바꾼다.
> **마스코트(2026-06-02 v2)**: 업로드된 앉은 호랑이=`tiger_idle.png`, 갓 까치 비행 2프레임=`magpie_wingup/wingdown.png`가 캐릭터 source of truth. `tiger_sleepy`·`tiger_thinking`은 화풍 이질 → 교체 1순위. 상세는 BIBLE §2.

---

## 앱 개요

**Hangul Sori (한글소리)** — 독일어권 사용자를 위한 한국어 학습 Flutter 앱.
대상: 독일어 모국어 사용자 (UI 언어 독일어/영어, 학습 내용 한국어).
플랫폼: Android (주), iOS, Web (Chrome 개발 테스트).
Firebase 프로젝트: `ko-lernen-app`

---

## 기술 스택

- **Flutter** 3.x / Dart 3.x (null-safety)
- **Firebase**: Auth (익명 + Google 링크), Firestore (cloud sync), Remote Config (palette kill-switch)
- **로컬 저장**: `shared_preferences` (`StorageService`)
- **TTS**: `flutter_tts`
- **로컬라이제이션**: ARB (`l10n/`) — DE/EN 지원, `AppL10n.of(ctx)` 사용

---

## 설치된 GitHub 스킬 → 요청 라우팅 (2026-08-13)

전역 설치 위치 `~/.agents/skills` (확인: `npx skills ls -g` / 갱신: `npx skills update -g`).
**아래 상황에 해당하면 작업 전에 그 스킬을 먼저 호출한다.**

| 요청 / 상황 | 스킬 |
|---|---|
| 새 기능·설계 요구사항을 캐물어 다듬기 | `grill-me` (ADR·용어집까지 남길 땐 `grill-with-docs`) |
| 코드베이스 구조 개선점 스캔 | `improve-codebase-architecture` |
| 브랜치·PR·작업분 리뷰 (표준 vs 스펙 2축 병렬) | `code-review` |
| 세션 종료·에이전트 전환 | `graphify update .` (그래프 갱신, 의무 — 수기 handoff 폐지) |
| `flutter analyze` 경고 정리 · `dart fix` | `dart-run-static-analysis` |
| 런타임 에러·스택트레이스 수정 | `dart-fix-runtime-errors` |
| 순수 Dart 로직 유닛 테스트 | `dart-add-unit-test` |
| 커버리지(LCOV) 수집 | `dart-collect-coverage` |
| 위젯 테스트 추가 (`WidgetTester`) | `flutter-add-widget-test` |
| `integration_test` · 사용자 플로우 자동화 | `flutter-add-integration-test` |
| UI/Logic/Data 레이어 리팩터 | `flutter-apply-architecture-best-practices` |
| ARB·l10n 설정 (DE/EN) | `flutter-setup-localization` |
| 반응형 레이아웃 (폰·태블릿·폴더블) | `flutter-build-responsive-layout` |
| RenderFlex overflow · unbounded 제약 | `flutter-fix-layout-issues` |
| `firestore.rules`·Storage rules 감사 | `firebase-security-rules-auditor` |
| Firestore 모델링·쿼리·인덱스 | `firebase-firestore` |
| 익명↔Google 링크 등 Auth | `firebase-auth-basics` |
| Firebase CLI·프로젝트 전환·config 파일 | `firebase-basics` |
| 크래시 리포팅 | `firebase-crashlytics` |
| 실제 브라우저 조작·스크린샷·탐색적 QA | `agent-browser` |
| 로컬 Flutter web 앱 Playwright 검증 | `webapp-testing` |
| DE/EN 카피의 AI 티 제거 | `humanizer` (프로젝트 `.agents/skills/humanizer`, `-g` 불필요) |
| 영어/브리프 → 네이티브 독일어 (번역투·Denglisch) | `lokalisieren-de` |
| 독일어 AI 티 제거 | `humanizer-de` |
| du/Sie 일관성 | `du-sie-check` |
| 학습 콘텐츠 KO↔DE/EN 의미·권한·화행 검수 | `beyond-humanizer` (자연스러움만으로 직책·절차를 만들지 않음) |
| 위 표에 없는 능력이 필요할 때 | `find-skills` (설치 후보 탐색) |

⚠️ 스킬은 조언·절차서일 뿐 이 저장소의 규칙보다 우선하지 않는다. 충돌 시 **AGENTS.md 가 이긴다**
(특히 커밋 금지·SESSION_LOG 의무 없음·하드코딩 문자열 금지·`if/else` 중괄호).

---

## 토큰 절약 도구 (2026-08-19)

두 오픈소스 도구를 Claude Code에 붙여 탐색/리뷰 시 토큰 낭비를 줄인다. 둘 다
저장소별 설정(`.mcp.json`/`.claude/`)이라 **머신마다(Jin의 Mac 포함) 아래 설치를
한 번씩 해야** 적용된다 — repo clone만으로는 안 붙는다.

### Ponytail — 과설계 방지 (Claude Code 플러그인)
`DietrichGebert/ponytail` (npm `@dietrichgebert/ponytail`, MIT). "게으른 시니어처럼
생각하기"를 강제해 불필요한 코드 생성을 줄인다(평균 ~54% 코드 감소 주장).

```bash
claude plugin marketplace add DietrichGebert/ponytail
claude plugin install ponytail@ponytail
```

| 명령 | 용도 |
|---|---|
| `/ponytail [lite\|full\|ultra\|off]` | 강도 조절/비활성화 |
| `/ponytail-review` | 현재 diff 과설계 검토 |
| `/ponytail-audit` | 전체 저장소 감사 |
| `/ponytail-debt` | 지연 작업 목록 |

### code-review-graph — 구조 그래프 기반 MCP 탐색/리뷰
`tirth8205/code-review-graph` (PyPI `code-review-graph`, MIT). Tree-sitter로
코드베이스를 그래프화해 두고, 변경 시 영향받는 caller/dependent/test만 골라
읽게 한다 — Grep/전체 파일 스캔보다 토큰이 적게 든다.

```bash
pipx install --backend pip code-review-graph   # 또는 pip install
code-review-graph install --platform claude-code   # .mcp.json·.claude/settings.json 훅 생성
code-review-graph install --platform codex --no-instructions --no-skills   # Codex도 쓸 거면
code-review-graph build                             # 그래프 최초 빌드 (수백 파일당 수십 초)
```

설치 시 자동 생성/수정되는 것: `.mcp.json`(MCP 서버, `uvx code-review-graph serve`로
실행 — 머신에 `uv`만 있으면 됨), `.claude/settings.json` 훅(Edit/Write 후 그래프
증분 갱신, SessionStart에 상태 출력), `.claude/skills/{debug-issue,explore-codebase,
refactor-safely,review-changes}`, `.gitignore`에 `.code-review-graph/`(그래프 DB —
로컬 산출물이라 커밋 안 함, 머신마다 `build` 필요). Codex는 저장소 밖
`~/.codex/config.toml` + `~/.codex/hooks.json`(전역, 머신별로 한 번씩 — repo에는
안 잡힘)에 MCP 서버를 등록한다. `--no-instructions`는 이 저장소 CLAUDE.md/AGENTS.md
자동 주입을 막는 옵션(위 경고 참고), `--no-skills`는 Claude 설치 때 이미 만들어진
`.claude/skills/*`와 중복 생성을 막는 옵션.

**⚠️ 설치 스크립트가 기본으로 `CLAUDE.md`에 MCP 툴 사용 지침을 주입하려 하는데, 이
저장소는 `CLAUDE.md`를 AGENTS.md 포인터 전용으로 유지한다 — 주입되면 되돌리고
아래 표만 참고할 것.**

| 도구(MCP) | 언제 |
|---|---|
| `semantic_search_nodes_tool` / `query_graph_tool` | Grep 대신 코드 탐색 |
| `get_impact_radius_tool` / `get_affected_flows_tool` | 변경의 영향 범위(blast radius) |
| `detect_changes_tool` + `get_review_context_tool` | 코드 리뷰 (위험도 스코어링 + 관련 스니펫만) |
| `get_architecture_overview_tool` / `list_communities_tool` | 아키텍처 개요 |
| `refactor_tool` | 리네임 계획·죽은 코드 탐지 |

그래프가 다루지 못하는 것만 Grep/Glob/Read로 폴백.

---

## 파일 맵 (SSoT)

### 진입점
- `lib/main.dart` — 라우트 테이블, Firebase/Ad 초기화, 팔레트 서비스. **`initialRoute: '/splash'`** — 스플래시 → 인트로/온보딩/홈 분기. **Analytics/Crashlytics는 opt-in** (2026-06-12): Manifest/Info.plist `*_collection_enabled=false` + `PrivacyConsentService.applyStored()`가 저장된 동의를 SDK에 적용
- `lib/screens/intro_gate_screen.dart` — 솟을대문 시네마틱 인트로 (Phase 1)
- `lib/motion/transitions.dart` — 공유 화면 전환 (`SoriTransitions.fadeScale`)

### 라우트
| 경로 | 화면 |
|---|---|
| `/intro` | IntroGateScreen (솟을대문 시네마틱 인트로 — **앱 진입점**) |
| `/` | **AppShell** (BottomNav 4탭 셸 — 홈/배우기/연습/단어장. 2026-06-05 IA 재설계) |
| `/onboarding` | OnboardingLevelScreen (첫 실행 레벨 선택) |
| `/vocab` | **VocabPacksScreen** (단어팩 그리드 — v2.0) |
| `/vocab/pack` (args: packId) | VocabPackScreen (Learn→Quiz→Boss 단계) |
| `/vocab/result` (args) | VocabPackResultScreen |
| `/vocab/recall` (args: packId) | VocabPackRecallScreen (선택형 Boss 단어 한국어 타이핑 회상) |
| `/vocab/legacy` | LegacyVocabScreen (구 플래시카드) |
| `/grammar` | GrammarScreen |
| `/hangul` | HangulScreen |
| `/chosung` | ChosungQuizScreen (초성 퀴즈 A1-C2) |
| `/wordle` | WordleScreen (한글 워들) |
| `/settings` | SettingsScreen |
| `/stats` | StatsScreen |
| `/profile` | ProfileScreen (프로필 허브 — 정체성·계정상태·요약 통계, 게스트→Google 유도. 진입: 홈 `_TopBar` 사람 아이콘) |
| `/scenarios` | ScenariosListScreen |
| `/scenario` (args: scenarioId) | ScenarioPlayerScreen |
| `/listening` | ListeningScreen (v1 — 시나리오 TTS 재생 + 자막 토글) |
| `/kkeunmari` | KkeunmariScreen (끝말잇기 호랑이↔사용자 턴제, 30s 타이머) |
| `/quests` | QuestsScreen (특별 퀘스트 — 마당 장식 언락) |
| `/book` | BookCaptureScreen (★ 책 한 컷: 사진→OCR) |
| `/book/preview` (args) | BookPreviewScreen (OCR 텍스트 수정) |
| `/book/result` (args) | BookResultScreen (단어·문법·문장 분석 결과) |
| `/vocab_notebook` | BookCaptureScreen(captureMode: notebook) — 단어장 사진 |
| `/vocab_notebook/result` (args) | VocabNotebookResultScreen (OCR에서 그 단어 쌍만 검토) |
| `/vocab_notebook/practice` (args: packId) | VocabNotebookPracticeScreen (카드·짝맞추기·받아쓰기·퀴즈·한자/유의어) |
| `/vocab_notebook/studio` (args: packId) | VocabNotebookStudioScreen (고른 단어로 기존 게임 만들기) |
| `/vocab_notebook/nuance` (args: packId) | VocabNuanceScreen (유의어·격식·한자 뿌리 비교 놀이) |
| `/bookshelf` | BookshelfScreen (내 책장 + 커스텀팩) |
| `/bookshelf/page` (args: pageId) | BookshelfPageScreen |
| `/custom_pack/play` (args: packId) | CustomPackPlayScreen (플립카드 학습) |
| `/custom_pack/edit·quiz·matching·typing` (args: packId) | 커스텀팩 편집 / 4지선다 / 짝맞추기 / 받아쓰기 |
| `/wordbook/search` | WordbookSearchScreen (내 저장 단어 통합 검색 + 품사 필터 — 2026-06-03) |
| `/word_web` | WordWebScreen (학습한 단어의 비슷한 말·반대말·연관어·표현. 기본은 `vokSeenIds`, 비면 레벨 누적 둘러보기) |
| `/dojangcheop` | DojangcheopScreen (도장첩 — 팩 클리어로 획득한 단청 도장 8 motif 갤러리. 진입: VocabPacksScreen AppBar) |
| `/gye/create` | GyeCreateScreen (계 만들기 — 이름·닉네임→6자리 코드 생성·공유) |
| `/gye/join` | GyeJoinScreen (계 입장 — 코드+닉네임 가입). 진입: 홈 둘러보기 "Lern-Gye" 카드→chooser 바텀시트 |
| `/gye` (args: gyeId) | GyeScreen (계 마당 — 멤버수·주간목표바·공동한옥(gye_* 8 합성)·피드·스티커 FAB·⋮멤버/나가기). 생성/입장 성공 시 진입 |
| `/gye/members` (args: gyeId) | GyeMembersScreen (멤버 목록 + 신고 다이얼로그). 진입: GyeScreen ⋮ |

### 서비스
- `lib/services/auth_service.dart` — Hybrid Auth. 항상 익명 로그인, Google 링크 선택. **주의**: web에서 Firebase 미설정 시 crash 방지를 위해 `_auth`가 nullable getter임.
- `lib/services/palette_service.dart` — Remote Config `palette_variant` 키로 단청/teal 토글. `paletteVariantNotifier` (ValueNotifier) → main.dart ListenableBuilder에서 ThemeData 재빌드.
- `lib/services/storage_service.dart` — SharedPreferences 래퍼 (레벨, streak, XP 등)
- `lib/services/access_snapshot_service.dart` — 서버 소유 접근·AI 한도 스냅샷을 조회하고 계정·앱 수명주기에 맞춰 갱신. 결제나 콘텐츠 게이트를 담당하지 않음.
- `lib/services/data_loader.dart` — CSV/JSON 에셋 로드
- `lib/services/theme_service.dart` — 다크모드 toggle
- `lib/services/locale_service.dart` — 언어 선택 (DE/EN)
- `lib/services/kkeunmari_engine.dart` — 끝말잇기 풀 로더 + chain 검증 + 호랑이 다음 단어 선택 (`is_dead_end` 회피 우선)
- `lib/services/tts_service.dart` — **고품질 한국어 음성: 캐시우선 3단, 캐시 리비전 v3** (① 로컬캐시 `tts_v3_{voice}_{sha1}.mp3` → ② Firebase Storage `tts/v3/{voice}/{sha1}.mp3` 사전생성 → ③ Cloud Function 동적합성; OS 음성 폴백 없음). `speak(text,{voice})`/`speakSlow`/`setRate` 인터페이스 유지. voice: **female=Chirp3-HD-Zephyr**, **male=Chirp3-HD-Enceladus**. 정본 시나리오는 `playerCharacterId`와 실제 speaker ID를 캐릭터 프로필로 해석해 음성을 정하며, 캐릭터 ID가 없는 구형 장면에만 user=여 / 그 외=남 규칙을 폴백으로 쓴다. 나머지 기본 발화는 텍스트 SHA-1 기반 `auto` 정책으로 앱과 사전생성기가 같은 성별을 결정한다. **2026-09-22 corpus 12,630 (female 6,508 / male 6,122; `assets/data/tts_canonical_manifest.json`의 voices 배열 기준). 같은 날 `python tool/generate_tts.py --verify-storage` 읽기 검사: expected 12,630 / remote 21,143 / missing 0 / stale 8,513. 이는 키 완전성 검사이며 모든 클립의 사람 청취·실기기 재생이나 최신 함수 소스 배포를 뜻하지 않는다.** ⚠️ 콘텐츠 배치를 추가하면 이 숫자가 바로 낡는다 — 배치 직후 `python3 tool/generate_tts.py --verify-storage` 로 확인하고 누락이 있으면 `--missing-from-storage` 를 돌릴 것. 정본 후보는 `--scenario-pending-manifest`를 정확한 범위로 사용하고 `--verification-output` 영수증의 누락 0을 승격 전에 확인한다. 실제 음성명은 CF에만 있고 클라는 'female'/'male'만 전송한다. `audioplayers` 재생, sha1 키 계약은 `functions/tts/tts_contract.js` + `tool/generate_tts.py` + `test/tts_cache_key_test.dart` 3중 고정(동일 벡터). 버킷 `ko-lernen-app.firebasestorage.app`(europe-west3). 동적 CF `functions/tts/synthesize_tts`(callable, App Check enforce).
- **책 한 컷 (Phase 5)**:
  - `lib/services/snap_ocr_service.dart` — ML Kit **on-device 한국어 OCR** (`OcrResult`). 이미지 기기 밖 전송 X.
  - `lib/services/book_analysis_service.dart` — Cloud Function 클라이언트 + 오프라인 stub. `setEndpoint(url)` / `analyze(text, targetLang)`. endpoint 빈 값/장애 시 문법패턴만 폴백.
  - `lib/services/bookshelf_service.dart` — BookPage 로컬(`kl_bookshelf_v1`) + best-effort Firestore `users/{uid}/bookshelf/{id}`.
  - `lib/services/custom_pack_service.dart` — 커스텀팩 **로컬 only**(`kl_custom_packs_v1`). createFromPage/getAll/save/delete. **`quickAdd`**(고정 id `cp_quick_v1` "⭐빠른저장" find-or-create + 한국어 dedup, enum `WordbookAddResult`) — 전역 "＋단어장"의 코어.
  - `lib/widgets/sori/wordbook_add.dart` — `addToWordbook(ctx, korean,…)` + `AddToWordbookButton`(compact). 6개 학습화면(review·chosung·wordle·vocab_pack·smalltalk·scenario_player)에서 호출.
- **단어팩 (Phase 1·2)**: `lib/services/vocab_pack_service.dart` (2026-09-22 `assets/data/korean_vocab.csv`의 2,944행·서로 다른 `pack_id` 252개 기준; 초안 팩·콘텐츠 표본 승인과 구분) + `pack_progress_service.dart` (진행도 로컬+Firestore `users/{uid}/packs`).
- **한옥/퀘스트 (Phase 3·4)**: `lib/services/hanok_stage_service.dart` (진행도→한옥 12단계), `quest_tracker.dart` (특별 퀘스트), `daily_char_service.dart` (오늘의 글자).
- **동기화**: `lib/services/cloud_sync.dart` + `firestore_progress_service.dart`, `scenario_loader.dart` (시나리오 JSON).
- **계(契) (Phase 6·7·8 — 클라 완성 / CF 부분배포)**: `lib/services/gye_service.dart` (CRUD·6자리 코드·한도 3계/계10명·욕설·`sendSticker`·신고·나가기) + `lib/models/gye.dart` + `lib/data/profanity_denylist.dart` (`containsProfanity`) + `lib/services/age_gate_service.dart` (GDPR-K 16세). **UI 6화면 전부 구현**: create/join/gye(마당+공동한옥)/members + 홈 chooser, 스티커(catalog 30·`StickerPicker`·feed 렌더), `weekly_goal_bar`·`gye_hanok`·`gye_feed`. `firestore.rules` `gye/{gyeId}` 활성(멤버/계장/active/admin 게이트·reports collectionGroup·append-only). **CF `functions/gye/index.js`(v2/2nd gen, europe-west3) 3함수 코드 완성** — `on_pack_cleared`·`weekly_goal_rollover`·`on_report_created`. ✅ **배포(2026-06-05): CF 4종 전부 europe-west3·2nd gen·nodejs22·ACTIVE** — 계 자동집계(`on_pack_cleared`)·자동정지(`on_report_created`)·주간롤오버 프로덕션 작동. 미검증(Jin): 2계정 실동작 E2E·FCM 실도달·rules 재배포·admin claim. 상세 = 2026-06-05 세션로그.

### Sori 디자인 시스템 (`lib/widgets/sori/`)
- `tokens.dart` — **단일 색상 소스** (v6.0 단청 팔레트). `SoriColors`, `Spacing`, `SoriRadius`, `SoriElevation`, `SoriSurfaces`, **`SoriBreakpoints`(phone content=480·navigationRail=600·grid=600·tablet=720·wideTablet=1024)** 및 `soriComfortScale`(태블릿에서 앱 제어 글자/터치 영역 최대 10%, OS 접근성 글자 확대와 독립)
- `responsive.dart` — **반응형 콘텐츠 폭 클램프**. `soriClampPadding(width, {maxWidth, base})` + `SoriContentClamp`(LayoutBuilder 래퍼)는 폰에서 기존 480dp 컬럼을 보존하고 600--720dp 구간에서 탐색 화면을 640dp 컬럼까지 부드럽게 확장한다. 배경은 풀블리드, 집중형 학습 화면의 명시적 480dp 클램프는 유지한다.
- `hanok_tokens.dart` — 한옥 전용 색상 (단청 4색)
- `card.dart`, `button.dart`, `chip.dart`, `progress.dart`, `badge.dart`, `pressable.dart` — UI 컴포넌트
- `mascot.dart` — `Mascot.tiger` / `Mascot.magpie` (v6). **자산은 `assets/illustrations/mascot/`에 분리된 포즈 PNG**: 호랑이 5(idle/blink/happy/celebrate/sad) + 까치 4(perched/wingup/wingdown/celebrate). emotion → 포즈 매핑 (celebrate/worry/sleepy/surprised/thinking/neutral/smile). `tiger_thinking`/`tiger_sleepy`/`tiger_neutral`/`magpie_worry`는 Jin이 추후 추가하면 자동 사용, 미존재 시 errorBuilder fallback.
- ~~`tiger_stage.dart` / `tiger_stage_rive.dart`~~ — **2026-08-06 폐지**. 프레임 44장 애니메이션과 Rive 폴백을 함께 삭제했다. 홈이 `CharacterClipPlayer` 로 옮겨간 뒤 어떤 화면도 `TigerStageVideo` 를 만들지 않아 체인 전체가 데드코드였다. 프레임은 `assets_unused/illustrations/tiger_anim/` 으로 이동. 현재 정본은 `character_clip.dart` + `assets/video/character/`(호랑이 12클립), 영상 불가 시 `mascot.dart` 정지 PNG.
- ~~`tiger_stage_rive.dart`~~ — 위 항목과 함께 2026-08-06 폐지(Rive 리깅 폴백 체인 삭제). 현재 정본은 아래 `tiger_video.dart` 하나뿐이다.
- `tiger_video.dart` — **호랑이 영상 위젯 2종** (Jin 제작 mp4, 2026-06-12). ① `TigerStageVideo`(홈 밴드): 인사 `tiger_greet.mp4` launch당 1회 → 150ms 크로스페이드 → `tiger_pace.mp4` 무한루프, 항상 무음. ② `TigerGreetClip`(온보딩 첫 만남): 인사 영상 + `sfx/tiger_greet.mp3` 음성 1회. 영상이 H.264(알파 없음, 흰 배경)라 **`ColorFiltered`+`BlendMode.multiply`로 흰 배경을 크림에 흡수**(⚠️ 캔버스 saveLayer 블렌드는 비디오 Texture 레이어에 안 먹힘 — 반드시 ColorFiltered). multiply 특성상 **밝은 배경 전용** → 다크/reduce-motion/`videoReady=false`(테스트)/로드 실패 시 `mascot.dart` 정지 PNG 폴백(2026-08-06 폐지된 `TigerStageRive`/프레임 시퀀스가 아니다). `videoReady`는 main.dart에서만 true. 탭 비가시(`TickerMode.getValuesNotifier`)·앱 백그라운드 시 pause. 홈 `_TigerHero`가 이걸 사용(rive·프레임은 이미 폐지됨 — 폴백은 정지 PNG 하나뿐).
- `mascot_pop.dart` — 퀘스트 피드백용 팝업 마스코트
- `hanok/` — 한옥 장식 위젯 (단청 divider, 기와 패턴, 처마, 창살, 마당 배경)
- `motion.dart` — `SoriEntrance`(진입 fade+slide+scale), `SoriPulse`(무한 idle 강조). **`SoriMotion.reduceMotion(context)` 헬퍼** — `MediaQuery.disableAnimations` 시 정적 fallback. 계약 상세는 "### 모션"(§주요 패턴 & Gotchas) 참고.
- `ambient_particles.dart` — 매화 꽃잎(light) / 불씨(dark) 입자. reduce-motion 시 SizedBox.
- `flying_magpie.dart` — 홈 상단을 가로지르는 비행 까치. reduce-motion 시 SizedBox.
- `empty_state.dart` — **표준 빈/오류 상태**. `SoriEmptyState(asset, title, body, ctaLabel, onCta, secondaryLabel)`. 일러스트 errorBuilder가 아이콘 fallback.
- `hanok_header.dart` — 10:3 wide 한옥 헤더 배너. 자산 미존재 시 단청 그라데이션 + 아이콘 fallback.
- `madang_background.dart` — 한옥 12단계 배경. 3단계 fallback: `hanok_stages/stage_{slug}_{light|dark}.png` → `hanok/madang(…).png` → 그라데이션. **dark stage PNG 0/12 → 다크모드는 그라데이션.**
- `hanok_cinematic.dart` — 단계 전환 시 1회 시네마틱 (Storage gating).
- `decoration_layer.dart` — 퀘스트 보상 장식 합성. 미존재 PNG는 초록 원형 placeholder.
- `dancheong_stamp.dart` — 단청 도장 (CustomPainter, PNG 미참조).
- `pack_card.dart` / `celebration.dart` — 단어팩 카드 / 축하 burst.
- `module_card.dart` — **ModuleCard** 공유 컴포넌트 (home·허브 3종 공용, 2026-06-05 추출).
- `feature_coach.dart` — **FeatureCoach** 마스코트 바텀시트 코치마크 (account_nudge 일반화, 2026-06-05).
- ✅ 모션 시스템 일원화 완료 — `flutter_animate` 패키지 제거. `motion.dart` + `lib/motion/transitions.dart` 둘만 공존 (역할 분리: entrance vs route transition).

### 데이터
- `assets/data/korean_vocab.csv` — 단어장 (level 필드: A1/A2/B1/B2/C1/C2)
- `assets/data/grammar.csv` — 문법
- `assets/data/scenarios_{a1,a2,b1,b2,c1,c2}.json` — 회화 시나리오, **레벨 샤드 6개**
  (2026-08-17). 단일 `scenarios.json` 은 없다. 읽기/쓰기는 파이썬
  `tools/content_factory/scenario_store.py`, Dart 테스트는
  `test/support/scenario_json.dart`, 런타임은 `ScenarioLoader.load()`(전 레벨) /
  `loadLevel()`(단일 샤드, 상주 2). 칸(`shelf`)·배경(`backdrop`) 필드는 필수이며
  칸 정의는 `tools/content_factory/shelf_assignment.py` 가 정본이다.
  배경은 더 이상 Dart 에 없다 — 신규 시나리오의 `lib/` 수정은 0회다.
- `assets/data/kkeunmari_pool.json` — 끝말잇기 단어 풀
- `assets/data/word_relations.json` — 학습 단어 단어망(비슷한 말·반대말·연관어·표현). 코스/한옥 권한 없음.
- `assets/data/grammar_patterns.json` — 문법 패턴 정규식 (책 한 컷 오프라인 stub용). **Cloud Function 쪽 `functions/analyze_korean_text/grammar_patterns.json`과 schema 동기 필요.**
- 단어팩(117)은 별도 파일이 아니라 `korean_vocab.csv`의 `pack_id`/`pack_order`/`is_review_boss` 컬럼에서 파생.
- ✅ **콘텐츠 언어 (2026-08-15 갱신)**: `korean_vocab.csv` `english`/`pos_en`/`example_english`(1,188/1,188)·`grammar.csv` `_en` 컬럼(176/176) 채움 — `meaning(lang)` 헬퍼로 EN UI 사용자도 영어 학습 콘텐츠 표시. (구 "독일어 전용" 메모는 stale.)
- `docs/CONTENT_LEVEL_BIBLE.md` — 레벨 기준 정본, 콘텐츠 추가 전 필독.
- `tools/content_factory/lexicon/` — 국립국어원 등급 사전(공공누리 1유형).
- `tool/audit_content_levels.py` — 레벨 감사기, 리포트 `docs/data/content_level_report.md`.
- `tools/content_factory/cefr_matrix/` — **CEFR 커리큘럼 매트릭스 정본**(2026-09-09): KO/EN/DE
  A1–C2 × 주제·문법·기능(Sprachhandlungen)·텍스트 유형(Textsorten)·어휘 영역·문체.
  `taxonomy.json`(언어 독립 id + 앱 라벨 alias) + `ko.json`(국제통용 문법 336 전수·앱 grammar id
  앵커) + `en.json`(CEFR-J/EGP 인용) + `de.json`(Profile deutsch·Goethe·DTZ). README 가 근거
  등급(`provenance`)과 편집 규칙을 갖는다.
- `tool/audit_curriculum_matrix.py` — 매트릭스 갭 감사기(8개 표면 대조). 리포트
  `docs/data/curriculum_matrix_report.md`, 매트릭스 전문 `docs/data/cefr_curriculum_matrix.md`
  (`--write-matrix`), 갭 CSV `tool/curriculum_matrix_gaps.csv`, 카운트
  `tool/curriculum_matrix_summary.json`. 콘텐츠 배치를 추가하면 다시 돌려 산출물을 함께 커밋한다
  (`test_audit_curriculum_matrix.py` 가 신선도·하향 래칫을 지킨다).
- `tools/content_factory/cefr_matrix/phases.json` — **A1–C2 Learning Phase 정본**(2026-09-09):
  영어권·독일어권 학습자용 학습 단계. 레벨당 3–6 Phase, 누적 번호 `KP01…`, Phase 마다 16필드
  (주제·문법 실형태·기능·어휘·텍스트 유형·4기술·발음·화용/문체·선수 조건·EN 브리지·DE 브리지·
  전이 경고·숙달 점검) + 문법 의존 지도. 곁 파일 `cross_mapping.json`(삼언어 개념 대조),
  `transfer.json`(EN→KO·DE→KO 전이), `phase_review.json`(배열·갭 소견).
  **불변식: 국제통용 336 형태가 정확히 한 Phase 에서 한 번 도입된다** — 어기면 감사기가 error.
- `tool/audit_learning_phases.py` — Phase 검증·문서 생성기. PART 1~8 문서를
  `docs/data/korean_learning_phases_part*.md`(PART 5 는 레벨별 파일) 로, 마스터 매트릭스를
  `tool/learning_phase_master_matrix.csv` 로, 소견을 `tool/learning_phase_findings.csv` 로 낸다.
  `--check` 가 신선도·error 게이트(`test_audit_learning_phases.py`).

### 에셋 (2026-05-26 복원 후 최종)
- `assets/icons/HanLogo.png` — **현재 앱 아이콘 소스** (Gemini 생성, 1024×1024, 갓+한)
- `assets/icons/icon-192.png` — pubspec 등록된 192 buffer
- `assets/illustrations/hanok/` — 한옥 공간 자산 (모두 사용 중):
  - `madang(light).png` / `madang(dark).png` — 홈 배경 (낮/밤)
  - `gate_door_left.png` / `gate_door_right.png` / `gate_frame.png` — IntroGateScreen GateArt 합성
  - `gate.png` — 한옥 솟을대문 단일 일러스트 (홈페이지 final-cta 배경, 앱은 미래 사용)
  - `welcome-hero.png` — 호랑이+어깨 까치+단청 점 통합 일러스트 (앱 미래 사용, 홈페이지 mascot-strip는 docs/assets/ 사본 사용)
  - `porch.png` — Chosung/Wordle 80px banner
  - `study.png` — Vocab/Grammar 80px banner (신규 `study_classroom.png`/`study_scholar.png`가 들어오면 자동 교체)
  - `calligraphy.png` — Hangul 화면 헤더
- `assets/illustrations/mascot/` — 분리 포즈 PNG (Mascot 위젯 소스, 11종):
  - 호랑이 7: `idle`, `blink`, `happy`, `celebrate`, `sad`, `neutral` (← tigerbasic1 복원), `smile` (← tiger_smile 복원)
  - 까치 5: `perched`, `wingup`, `wingdown`, `celebrate`, `perched_alt` (← v2 복원, fallback 다양성용)
- ~~`assets/illustrations/tiger_anim/`~~ — 프레임 44장. **2026-08-06 `assets_unused/illustrations/tiger_anim/` 로 이동**(pubspec 등록 해제 → 번들에서 제외). 44장 전부 `assets/video/character/` 의 상위 호환 클립으로 대체된다: 인트로 9→`tiger_rise`, idle 4→`tiger_rest`·`tiger_sitting2`, 좌우 보행 22→`tiger_walking_front`, stretch 3→`tiger_stretch`, roar 6→`tiger_roar`, 정적 폴백 `stand_greet`→`mascot/tiger_*.png`.
- `assets/video/home_hero/` — Today 전용 한지 매트 사전 합성 루프 2종:
  호랑이=`tiger_thinking_hanji.mp4`(10초 standing idle·중앙 1.2배),
  까치=`magpie_walking_front_hanji.mp4`(하단 1.2배). 둘 다 BT.709/tv의 실기기
  매트 `#FBF5EB`; 잘린 원샷 `tiger_rise_hanji`는 `assets_unused/video/`에 보존한다.
- `assets/illustrations/gye/` — 실제 가입 계의 진행도 합성 요소 8종
  (haenglangchae·byeoldang·jeongja·pond_large·garden·bridge·jangmyeongdeung_pair·gate_grand)은
  `GyeHanok`이 완성/다음/ghost 상태로 사용한다. 빈 Gye 소개는 이들을 모두 겹치지 않고
  단일 `gye_showcase_courtyard.webp`를 포스터로 쓰며, 빈 마당→완성 원샷
  `assets/video/gye/gye_shared_hanok_build.mp4`를 겹친다(2026-08-15 Jin 승인).
- `assets/illustrations/book/` — **책 한 컷 UI 일러스트 5, 전부 연결**(2026-06-03): empty_shelf→책장 빈 상태, camera_guide→book_capture idle, analyzing→book_result 로딩(`AppLoading.asset`), success→book_result 성공, error→book_result 에러(`AppError.asset`). 모두 errorBuilder→마스코트 fallback. 명세 §7.
- `assets/illustrations/scenes/` — 시나리오 backdrop 5종 (Jin 작업)
- `assets/illustrations/empty/` — 빈 상태 일러스트 3종 (Jin 작업)
- `assets/illustrations/error/` — 오류 상태 일러스트 2종 (Jin 작업)
- `docs/store/feature_graphic_v1_draft.png` — Play Store feature graphic 임시본
- `docs/assets/` — 홈페이지(hangul-sori.com) 자산: `logo.png`, `tiger.png`, `magpie.png`, `tiger_celebrate.png`, `favicon.png`, `welcome-hero.png` (mascot-strip), `gate.png` (final-cta 배경)
- ⚠️ **2026-05-25 → 26 변경 흐름**: 중복 마스코트 7장 + icon-512는 영구 삭제. 미참조 5장은 시각 검수 후 모두 복원 — tigerbasic1/tiger_smile/welcome-hero/gate는 적재적소 매핑(neutral/smile emotion + 홈페이지 hero/CTA), magpie_perched.v2는 fallback 다양성용 보존.

### 테스트
- `test/sori_stage_visual_evidence_test.dart` — SoriStage 5루트(Today/Lernen/Spiele/Hanok/
  Gye) UI 증거 PNG 파이프라인(`docs/screenshots/**`). `CAPTURE_SORI_STAGE_EVIDENCE` 플래그
  게이트, 기본 실행에서는 전부 skip. 재생성 명령·규칙은 "## PR·CI 규칙"의 "UI 루트 증거"
  참고.

---

## 브랜드 팔레트 (v6.0 단청)

| 역할 | 이름 | 값 |
|---|---|---|
| Primary | 녹청 | `#1F7A6B` |
| Accent | 석간주 적 | `#A0524A` |
| Tiger | 호랑이 주황 | `#FF8C42` |
| Gold | 황 | `#C99A2E` |
| Light BG | 한지 cream | `#FAF6EC` |
| Dark BG | 먹 ink | `#0E1A18` |

**Kill-switch**: Firebase Remote Config `palette_variant` = `"teal"` → `#2AB7A9` 레거시로 롤백.

---

## 주요 패턴 & Gotchas

### 학습 화면 크롬
집중형 학습/퀴즈 화면은 `SoriStudyFrame` 만 쓴다(X·홈·PopScope 확인 규칙 프레임 소유).
앱바 아래 TabBar/진행바는 `bottom:` 슬롯 — raw `Scaffold+SoriAppBar` 금지(가드:
`study_home_escape_guard_test`). `onLeave` 는 정리 훅이지 목적지가 아니다.

### 접근성 — Semantics 래핑
`Semantics(button: true, label:)` 아래 `ExcludeSemantics` 로 탭 위젯을 감싸면 tap 액션이
사라진다. 같은 콜백을 `Semantics.onTap` 에도 단다(가드: `semantics_tap_guard_test`). 새
버튼은 가능하면 `SoriPressable`/`SoriButton` 에 label 을 직접 주고 ExcludeSemantics 를
쓰지 않는다.

### 모션
`SoriEntrance`: reduce-motion = 타이머 0·즉시 최종상태(판정 `didChangeDependencies` 1회,
취소 가능한 `Timer`). `SoriPulse`: 무한 idle, reduce-motion·TickerMode 존중 — 무한 idle
모션이 있는 화면의 위젯 테스트는 `pumpAndSettle` 금지, `test/support/sori_stage_pump.dart`
사용(가드: `sori_stage_pump_guard_test`).

### Sori 디자인 시스템 (레이아웃 계약)
- Lernen의 각 학습·목록 상태는 시스템 영역과 키보드를 반영한 가용 높이에 맞춘다. 주요 버튼은 화면 안에 두고 긴 레벨별 콘텐츠와 목록은 앞뒤 버튼이 있는 페이지로 나눈다.
- iOS 본문 기본 17pt, 최소 11pt와 Dynamic Type을, Android는 Material 3 본문 16sp·주요 라벨 14sp 및 최대 200% 비선형 확대를 기준으로 한다. 사용자 글자 확대를 제한하지 않고 신규 조작 영역은 두 플랫폼에서 48 논리 픽셀 이상을 확보한다. [Apple 타이포그래피](https://developer.apple.com/design/human-interface-guidelines/typography) · [Apple 접근성](https://developer.apple.com/design/human-interface-guidelines/accessibility) · [Android Material 3](https://developer.android.com/develop/ui/compose/designsystems/material3) · [Android 글자 확대](https://developer.android.com/about/versions/14/features#non-linear-font-scaling)
- 루트 헤더 hero 제목은 390dp de/en ≤3줄, 접힌 바 제목은 nav 라벨(`soriStageNav*`,
  required) — 카피 변경 시 `sori_stage_root_header_lines_test`.
- 고정 높이 그리드 셀의 텍스트는 렌더와 같은 스타일·같은 문자열 형식으로 TextPainter
  실측; `SingleChildScrollView` 폴백은 계약 위반 감지용(`illustrated_card_overflow_guard_test`).
- **실서체 규칙**: fold·줄수·헤더 높이를 재는 테스트는 `test/support/real_fonts.dart` 의
  `loadSoriRealFonts()` 를 `setUpAll` 에서 호출한다 — 기본 테스트 폰트는 글리프가 1em 폭
  사각형이라 실제보다 2~3배 부풀린 측정값을 준다.

### Dart 문법
- `if/else` 반드시 중괄호 사용. 한 줄 생략 금지 (실제 오류 발생 이력 있음).
- 세미콜론 누락 주의.

### Web에서 Firebase
- `FirebaseAuth.instance`는 web에서 Firebase 미초기화 시 crash → `auth_service.dart`의 `_auth` getter가 try-catch로 nullable 반환하도록 수정되어 있음. 이 패턴 유지.

### 로컬라이제이션
- UI 텍스트는 `AppL10n.of(ctx).XXX` 사용. 하드코딩 금지.
- 독일어 = 주 언어. 새 문자열은 `l10n/app_de.arb` + `l10n/app_en.arb` 양쪽에 추가.

### 마스코트 (v6, 2026-05-25)
- `Mascot.tiger` / `Mascot.magpie` — 분리 포즈 PNG (`assets/illustrations/mascot/`).
- `emotion` 파라미터: celebrate/worry/sleepy/surprised/thinking/neutral/smile.
- 호랑이 매핑: celebrate=tiger_celebrate, worry=tiger_sad, sleepy=tiger_sleepy*, thinking=tiger_thinking*, surprised=tiger_happy, smile/neutral=tiger_idle (animate=true 시 blink 프레임).
- 까치 매핑: celebrate=magpie_celebrate, worry=magpie_worry*, animate 시 wingup/wingdown 교대, idle=magpie_perched.
- `*` 표시는 Jin이 PNG 추가 시 자동 사용. 미존재 시 _Fallback (색상 원+이모지).
- `animate: true` → hero 컨텍스트(결과/홈)용 부드러운 호흡 스케일 애니메이션.

### 아이콘 재생성
```bash
flutter pub run flutter_launcher_icons     # Android/iOS
npx sharp-cli --input assets/icons/HanLogo.png --output web/icons/Icon-192.png resize 192
npx sharp-cli --input assets/icons/HanLogo.png --output web/icons/Icon-512.png resize 512
```

### 개발 실행
```bash
flutter run -d chrome          # 웹 (개발)
flutter run -d <android-id>   # 안드로이드
```

---

## 현재 진행 중인 작업 (2026-08-19)

> 미완료 게이트만 적는다. 끝난 항목은 지우며, 이력은 `git log` / PR / `.claude/handoffs/`다.

- [x] **문화세계 현재 인계(2026-10-06)**: 원래 9단계 9/9 + Batch 38/39 정본 승격 + 후속 품질 Stage A/B/C 완료. 현재 live는 **196 scenarios / 609 scenario quests / 10 scenario-culture links / 5 derived story arcs**다. Batch 40은 **review_only_draft**이며 preview만 **201 scenarios / 624 quests**다. 다음 세션은 `docs/plans/2026-10-06-culture-world-current-handoff.md`를 먼저 읽고, 새 문화 subsystem을 만들지 말고 기존 authoring pipeline으로 콘텐츠 확장부터 진행한다. 핵심 편집 원칙은 **자연스러운 한국어 먼저 → 실제 대화에서 핵심어 추출 → CEFR 감사**이며, support role은 기존 generic role만 사용하고 recurring persona 관계 canon을 만들지 않는다. Living Korea 관련 `git log --all` 커밋은 현재 브랜치 정본과 구분해서 검토한다.

- [x] **문화세계 품질 후속 프로그램**: Stage A/B와 Stage C 전체 완료. 명시적 +2 이상 부채(over2/fallback/replacement backlog)는 전 종류 0이고, C-7.3에서 live vocab audit unknown 46건을 실제 task/domain owner 기준으로 모두 검토해 audit-level unknown도 전 종류 0으로 닫았다. C-7.4에서 `만났어요/잤어요/났어요/끝났어요` 같은 fused `ㅆ` polite-past lemma 복원을 좁게 추가해 cloze sentence unknown을 298→282/14,721(2.02%→1.92%, ratchet 1.93%)으로 더 낮췄다. vocab audit unknown ratchet=0, raw `word_grade()` smoke unknown≈0.40%(의도된 multiword/proper-name 12면), Grade 4 coverage missing=1813 유지. Stage C 종료조건(coverage ratchet active, over2/fallback/replacement backlog=0, audit-level unknown=0, residual sentence-token unknown<2%) 충족. 남은 sentence-token unknown은 선택적 morphology/segmentation 품질작업으로만 다루며 종료조건 부채가 아니다. 문화 metadata는 계속 mastery/reward owner가 아니며 TTS는 Jin이 VS Code에서 직접 처리하므로 이 프로그램에서 생성·덮어쓰기하지 않는다. 정본 계획: `docs/plans/2026-10-05-culture-quality-followups.md`.

- [x] **Tri-lingual native-usage corpus program**: 검수 여부와 무관하게 한글소리 전체 콘텐츠(live/reviewed/unreviewed/draft)를 32개 canonical topic taxonomy에 묶어 KO/EN/DE 실제사용 corpus를 수집한다. 콘텐츠 승인 상태와 언어사용 리서치 상태는 분리하며, community source(Reddit/TheQoo/공개 Blind mirror 등)는 word choice/collocation/tone/humor/register evidence로만 사용하고 법·의료·정책 사실 권위로 쓰지 않는다. KO/EN/DE profile은 서로 번역하지 않고 독립 조사하며, topic-level phrase bank + optional scenario/subtopic profile + cross-language category-shift/translationese risk를 축적한다. 정본 registry: `tools/content_factory/canonical_scenarios/trilingual_native_usage_registry_20261006.json`, 계획: `docs/plans/2026-10-06-trilingual-native-usage-corpus.md`. R-0 inventory 완료(32 topics); R-1 broad/deep corpus pass는 **32/32 topics = 96/96 KO·EN·DE profiles 완료**(Tier 1 13/13, Tier 2 12/12, Tier 3 7/7)했다. 진행률은 `tools/content_factory/audit_trilingual_native_usage_progress.py` + `tools/content_factory/review/trilingual_native_usage_progress_20261006.json`이 실제 source/pattern/register/avoid counts로 계산한다. R-4 content-topic ledger도 생성·확장 완료: `tools/content_factory/review/trilingual_content_topic_coverage_20261006.json` / generator `tools/content_factory/build_trilingual_content_topic_coverage.py`; draft-schema adapter pass 1 기준 tracked 19,776 rows 중 17,244 mapped, 2,532 explicit manual-review unmapped이며, 반복 draft schema 127 files를 item-level로 끌어올려 file-level explicit unmapped는 197→70으로 줄였다. Living Korea 23/23 mapped, 32/32 topic 모두 mapped content가 있고, draft/review approval state는 변경하지 않는다. topic-language broad-pass hard minimum은 independent source contexts 3 / normalized usage patterns 8 / register lanes 2 / translationese warning 1이며, 모든 KO/EN/DE profile에 `speechSurfaceNotes`를 두어 `ㅋㅋ/ㅎㅎ` 같은 display-only chat marker와 TTS spoken surface를 분리한다. 2026-10-06 최종 완료: 32/32 topics, 96/96 KO/EN/DE profiles deep-pass complete; 32/32 topic에 category-shift + pedagogical-alignment notes, 96/96 profile에 display/spoken/TTS notes. content coverage는 tracked 19,776 rows 중 17,244 mapped + 2,532 explicit manual-review unmapped(조용한 누락 0)이고, 반복 draft schema 127 files를 item-level로 추적해 file-level explicit unmapped는 70 files만 남았다. `dialogue_localization_contract_20261006.json`이 이 registry를 필수 입력으로 소비하고, `integrate_scenario_batch.py`는 future batch 39+ live promotion에서 `localizationContract + nativeUsageTopicIds` 및 declared topic deep-pass를 fail-closed 검증한다. research coverage는 content approval과 계속 분리된다.

- [ ] **Global Localization Canonicalization**: 2026-10-06 ??. 32-topic KO/EN/DE native-usage corpus? Living Korea? ??? ?? ???????? ???scenario/listening/exercise?? production localization layer? ????. ?? ??: `docs/plans/2026-10-06-global-localization-canonicalization.md`, ??: `tools/content_factory/canonical_scenarios/global_localization_contract_20261006.json`. ?? inventory? **22,631 surfaces**(canonical owner 9,339 / derived 13,292), KO/EN/DE ?? 0, canonical topic mapping **22,631/22,631**, topic review 0??. G-1 Living Korea **23/23 scenes / 138 turns**? EN?DE direct-from-KO QA ? batch 39 live ?? ??. G-2 owner audit 7,706/7,706 ???topic debt 0, vocab R4 82/82 direct-KO review ??(?? owner ?? 29). G-3 cloze/Satz 5,250 ? 4,641 owner-resolved, 609 explicit unresolved, post-reconcile drift 0. G-4 9,537/9,537 structural pass/topic mapped. ?? corpus/native QA? **11,307 raw occurrences ? 7,783 unique QA units ? 208 topic/register batches**? ?????, priority? P0 explicit native-risk ? P1 sensitive ? P2 register-sensitive ? P3 pedagogical/editorial ? P4 everyday core?. ?? **347/7,783 model-assisted direct-KO reviewed / 7,436 pending**, decision ledger? `global_localization_qa_decisions_20261006.json`; ? ? **56 unique units ?? / 291 ??**, P0? 0?? ???. ?? ?? ??? P0 ?? + P1 ?? ?? + conversational health_body 70 + money_finance_contracts 49 + services_public_admin 71 + technology_digital_ai 106??. smalltalk ??? frozen predecessor? ???? ?? `smalltalk_editorial_successors_20261006_global_localization.json` successor? ????. human-native sign-off? TTS audio(Jin ??)? ???? ?? open gate? ?? 7,436 unique units? P1?P4 ?? QA? 609 derived unresolved? ??? ???.

- [x] **Persona dialogue authoring contract**: 사용자 2회 대화 검수에서 확인된 자연스러움 기준을 `tools/content_factory/canonical_scenarios/dialogue_authoring_contract_20261006.json`으로 정본화했다. 앞으로 모든 신규/대폭 수정 persona-led 한국어 대화는 **관계·연대기·말투 확인 → 실제 상황/마찰 → 캐릭터별 human beat(장난/드라이 유머/리액션/애정/투덜거림 중 상황에 맞는 것) → 자연스러운 대화 완성 → 그 뒤 vocab/grammar/pragmatics/register mining → CEFR/LCP audit** 순서를 따른다. 관계별 register가 character base register보다 우선하며, 수진↔크리스티안 현재 연애 시점=상호 반말, 안드레아↔민호 부부 사적 장면=상호 반말을 강제한다. 안전/사기/의료/법률/전기 장면은 위험 자체를 농담거리로 삼지 않고 관계 texture만 살린다. 사람 대화보다 정보 설명이 앞서는 교과서식 장면, universal-expert persona, grammar-first 문장 강제, low-CEFR infantilization 금지. 인간 검수로 한국어 copy가 바뀌면 기존 mining을 폐기하고 반드시 재채굴·재감사한다. 화면용 대사의 `ㅋㅋ/ㅎㅎ` 등 chat marker는 display-only가 기본이며 TTS에서 문자 그대로 합성하지 않는다; TTS 전에 spoken surface를 별도 검수하고 TTS 소유권은 계속 Jin에게 있다. 신규 authoring brief/draft는 이 contract path를 명시해야 한다.

- [ ] **Living Korea 2025–26**: 2025-10-05~2026-10-05 대한민국 이슈를 11명 정본 페르소나의 생활·직무·관계 속 대화로 바꾸는 후속 프로그램. D-0 source/topic freeze, D-1 persona×topic `primary 2 + secondary 1`, D-2 scene-first 3 arcs/9 scenes, D-3 language mining(vocab 68 / grammar 53 / pragmatics 29 / register 19), D-4 LCP audit, D-5 source-backed contemporary culture cards까지 완료. 크리스티안 정본은 데이터 엔지니어가 아니라 `인터넷 시스템 통합·시스템 관리`를 배우는 24세 IT 교환학생이며 최근 시스템 보안에 관심이 생긴 상태. D-4 exit: 54 dialogue turns sentence unknown=0, mined vocab unknown=0, mined vocab over2=0, max sentence delta=+1. 실제 난도 부채는 대화 자체를 쉽게 다시 썼고, 현대생활어 exact owner는 `링크 A2`, `폴더 B1`, 사용자 검수 대화의 `보이스피싱/피싱 B1`만 좁게 추가했으며, 기존 morphology gap과 사용자 검수에서 드러난 회화체 활용·호격·채팅 웃음 처리를 보강해 global cloze sentence unknown도 282→277/14,721(1.88%, ratchet 1.89%)로 낮췄다. D-5는 first-wave 4개 card를 topic registry의 `topicId + factIndexes + sourceIndexes` 참조 구조로 만들어 별도 사실 원장을 만들지 않았고 33 tests + content validation 통과. D-6 relationship-graph 기반 cross-persona arc 검증도 완료해 3 arcs/9 edges 전부 canonical relationship type과 일치하고 invented relationship=0, invented authority=0으로 잠갔으며 19 tests + content validation 통과. D-7 freshness gate도 완료해 source/event window, status, persona topic refs, card/topic reviewAfter 일치, 실제 test-run date 기준 expiry를 CI에서 검증하며 D-0~D-7 focused suite 45 tests + content validation 통과. D-8 first-wave는 review-ready로 닫았고, 사용자 검수 후 수진↔크리스티안 현재 연애 시점은 첫 만남·초기 관계 예외를 제외하고 서로 반말로 정본화했다. second wave scene-first도 완료: 아직 대화가 없던 노동시간·인구/일가정·소상공인·관광·한류·APEC·폭염 7개 테마를 7 arcs/14 scenes/84 turns로 작성했고 Hyuna/Lena를 중심축으로 보강, 22 tests + content validation 통과. second-wave language mining 후 D-4 LCP audit까지 완료. 자연스러운 재작성/승급 후 current mining은 사용자 후속 검수 반영 후 vocab 71 / grammar 85 / pragmatics 46 / register 28. 84 dialogue turns sentence unknown=0, mined vocab unknown=0, over2=0, max delta=+1; lexicon 포함 169 tests + content validation 통과. 경주 답사 장면은 억지였던 Hyuna/Byeongcheol 조합을 대학 동기 Hyuna/Sujin으로 교체해 B2 유지했고, 전기안전 Byeongcheol/Sujin scene은 실제 `과부하/차단기/콘센트` 어휘를 살리기 위해 B1→B2로 승급, 현대문화 owner 한류/콘텐츠/캘린더 B1·맥락/전통 장신구/답사/다큐 B2를 좁게 추가, global cloze unknown 274/14,721(≈1.86%, ratchet 1.87%). second-wave 7개 source-backed card, 7 arcs/14 canonical relationship edge lock, first+second 통합 freshness, 전체 program manifest까지 완료. 전체 review-ready 범위는 11 personas / 11 topics / 10 arcs / 23 scenes / 138 Korean turns / 11 cards이며 모든 topic에 dialogue+card가 있고 card topic은 정확히 1회씩 커버. second-wave LCP는 84 turns unknown=0, mined vocab unknown=0, over2=0, max delta=+1; 유쾌한 대화 pass 후 global cloze unknown=274/14,721(≈1.86%, ratchet 1.87%). 수진↔크리스티안은 첫 만남·초기 관계만 해요체, 현재 연애 1년차는 상호 반말로 정본/테스트 고정. 안드레아↔민호도 부부 사적 장면은 상호 반말로 정본/테스트 고정. first+second wave current Korean copy는 2026-10-06 사용자 검수 checkpoint로 수락됐고, 검수 내용은 `docs/review/2026-10-06-living-korea-dialogue-tts-checkpoint.md`에 동결했다. 전체 관련 회귀 324 tests + content validation + non-Graphify diff check 통과. DE/EN localization은 23/23 scenes / 138 turns 완료했고 batch 39로 live Scenario promotion까지 완료했다. human-native sign-off는 주장하지 않으며 TTS만 계속 Jin 소유로 미수행이다. 보안 콘텐츠는 방어적 확인·권한·백업·업데이트·신고 범위만 허용하고 공격 절차는 금지. TTS는 계속 Jin 소유. 정본 계획: `docs/plans/2026-10-05-living-korea-2025-2026.md`, topic registry: `tools/content_factory/canonical_scenarios/contemporary_korea_topics_20251005_20261005.json`, scene draft: `tools/content_factory/drafts/living_korea_scene_first_drafts_20261005.json`, mining ledger: `tools/content_factory/review/living_korea_language_mining_20261005.json`, D-4 audit: `tools/content_factory/review/living_korea_lcp_audit_20261005.json`, D-5 cards: `tools/content_factory/drafts/living_korea_culture_cards_20261005.json`.

- [ ] **UI 실기기 게이트 (Jin)**: 덱 4방향 손맛·시스템 엣지·히어로 잘림, 승인 대기 중인
  아이콘/리소 자산을 실제 기기에서 검수한다. 승인 전에는 대규모 UI 재설계나 자산 덮어쓰기를
  하지 않는다.
  ⚠ `tiger_choose` 매트 그림자 24.1%는 수리가 아니라 per-clip 예산 완화(기본 0.06→0.25
  그랜드파더, `tool/clip_matte_report.json`·`tool/check_clip_matte.py`)로 게이트를 통과
  중이다 — 육안 확인 대상(`magpie_celebrate` 0.113/0.12·`magpie_flight` 0.172/0.18 동일).
- [ ] **살아 있는 한옥 V1 사용자 노출 게이트 (Jin)**: PR3 코드는 들어왔지만 **UI 호출자가
  0이다.** `HanokStateService`/`HanokExperienceProjector`는 `cloud_sync`·
  `account_reconciliation`·`hanok_cutover_service`만 사용하고, 사용자는 여전히 레거시
  한옥을 본다. 연결 전까지 레거시 한옥이 정본이다. PR-E/PR-F/Phase 3 생성은 미착수.
  `chore/hanok-pr-e-prep` / `chore/hanok-asset-ledger-backfill`을 잇지 말 것.
- [ ] **살아 있는 한옥 V1 PR4 자산 파이프라인**: A1 0–16 catalog·도구는 코드로 고정.
  승인되지 않은 이미지는 runtime/pubspec에 넣지 않는다. Codex 06이 앞줄 기둥 7개만
  그려 05~10 계보를 새로 만든다. BBANANA ledger는 이관하지 않음.
- [ ] **KO–EN–DE 콘텐츠 후속 검수**: 현재 범위·레코드 지문·검증 결과는
  `docs/content_qa/direct_editorial_audit_20261002.json`이 정본이다. 단어·예문,
  시나리오·듣기·게임의 미검수 범위와 스몰토크 레벨·페르소나·라우팅 소견을
  계속 검수한다. 원어민 승인·전 음성 청취·실기기 재생은 별도 미확인이다.
- [ ] **레벨 정본화 프로그램(LCP)**: PR-L1(바이블·사전·감사기·CI) → PR-L2(번들
  재분류+배포) → A1/A2 보강 배치 23+. 진행은 `.claude/handoffs/` 최신 파일.
- [ ] **TTS·Rules 배포 (Jin)**: 빈 캐시 거절·환급·12초 timeout·7초 deadline·
  fail-closed 선점은 `functions/tts` live에 아직 없다. indexes → rules →
  `functions:tts-firebase-functions`. 책 분석 Gen2는 별도 게이트. 서비스별 정확한
  중단 조건과 사후 증거는 `docs/store/firebase-backend-release-gates.md`가 정본이다.
- [ ] **책 한 컷 운영 게이트 (Jin)**: live Gen2는 구버전. Secret/Rules+TTL, Python Gen2,
  실기기 촬영 뒤에만 legacy cache 삭제.
- [ ] **릴리스 운영 (Jin)**: TestFlight 실기기, Android Internal 설치·App Check.
  Internal 업로드는 main CI의 명시적 opt-in, Closed 업로드는 `play_closed.yml`의
  exact-main-SHA `workflow_dispatch`다. Play Console 처리·테스터 설치·승격은 수동이다.

## 세션 기록 — graphify 북엔드 (수기 handoff 폐지)

> **변경사항을 수기 문서로 적지 않는다** (2026-08-23, Jin).
> `docs/SESSION_LOG.md`는 여러 에이전트가 맨 위에 붙여 merge conflict의 주원인이었고
> 세션마다 ~5만 토큰을 삼켰다(2026-08-19 폐지). 뒤이은 `.claude/handoffs/` 수기
> 인수인계도 같은 이유로 폐지하고, 그래프가 기록 매체를 대신한다.
>
> - **세션 시작:** 이 AGENTS(게이트) + `graphify query "<질문>"`.
>   넓은 탐색은 `graphify-out/wiki/index.md`, 관계 추적은 `graphify path "<A>" "<B>"`,
>   특정 개념은 `graphify explain "<개념>"`.
> - **세션 종료 / 에이전트 전환 / "저장하고 멈춰":** `graphify update .`
>   (AST 전용, API 비용 없음). 이걸로 세션을 닫는다.
> - **이력·이유:** `git log`와 PR 본문. graphify는 "지금 코드가 어떤 구조인가"만
>   저장하고 "왜 바꿨는가"는 저장하지 않는다 — 그러니 **커밋 메시지에 이유를 남긴다.**
> - **과거 자료:** `docs/SESSION_LOG.md`·`docs/SESSION_LOG_ARCHIVE.md`·
>   `.claude/handoffs/`는 검색용으로만 보존 — 자동 로드 금지, 신규 작성 금지.
>   Jin이 일기를 요청할 때만 예외. 로테이션은 `python tool/rotate_session_log.py --apply`.

## PR·CI 규칙 (AI 에이전트 필수)

> **⛔ PR 을 만들거나 갱신하면, CI 실행을 직접 확인할 때까지 끝난 게 아니다.**

**왜 이 규칙이 필요한가 (2026-08-06 실측).** Claude GitHub App 을 통해 만든 PR #5 는
`pull_request` 이벤트로 **CI run 이 아예 생성되지 않았다**. `ci.yml` 의 트리거는 정상이고
(`push:[main]` + `pull_request:[main]` + `workflow_dispatch`), Actions 도 정상이며
(`workflow_dispatch` 는 즉시 큐에 잡혔다), 2026-07-31 PR #4(사람이 만든 PR)에서는 자동 CI 가
정상 동작했다. 즉 **YAML 문제도 권한 문제도 아니고, PR 생성 경로(앱 vs 사람)의 차이**다.
Cloudflare 앱은 같은 PR 이벤트로 자기 체크를 붙였기 때문에 "체크가 하나 붙어 있다"는 겉모습에
속기 쉽다 — 그건 CI 가 아니다.

**따라서 PR 작업의 완료 조건은 다음 6단계다:**

1. 로컬 관련 검증을 끝내고, 연속 수정은 모아 브랜치를 한 번 push한다.
2. PR 생성 또는 갱신 뒤 현재 head SHA를 확인한다.
3. 그 SHA의 자동 CI run이 이미 생성됐는지 먼저 확인한다. 있으면 **수동 run을 추가하지 않는다**.
4. 자동 run이 없을 때만 `.github/workflows/ci.yml`을 PR head 브랜치에서 기본
   `task=ci`로 한 번 `workflow_dispatch`한다.
5. run ID와 `Select required checks` 결과를 확인하고, 변경 범위에 맞는 Analyze/Test/Build,
   Website, Book, Gye, Pronunciation 잡의 결과를 확인한다.
6. **현재 head SHA의 필요한 run이 존재하고 결과를 확인하기 전까지 "PR 준비됨"이라고
   보고하지 않는다.**

**비용 안전장치.** 기본 `task=ci`는 `main`과 PR head의 차이를 읽어 필요한 영역만 연다.
앱 변경은 Flutter, `functions/analyze_korean_text/**`는 Book,
`functions/gye/**`는 Gye, `functions/pronunciation/**`는 Pronunciation,
`hangul-sori-site-local/**`는 Website만 실행한다. 공용 Rules·Firebase 설정·CI 자체 변경은
관련 게이트를 보수적으로 함께 연다. 일반 Markdown/세션 로그만 바뀐 push/PR은 run 자체를
만들지 않는다.

**PR은 범위 테스트, main은 전체 (2026-08-17, Actions 3,000분 소진 뒤 도입).**
`pull_request`의 Analyze & Build는 (1) draft PR이면 아예 돌지 않고, (2) `changes` 잡의
`.github/scripts/select_flutter_tests.py`가 변경 파일의 Dart import 폐포로 고른 테스트 +
상시 가드(`.github/scripts/select_flutter_tests.py`의 `ALWAYS_ON_TESTS` 실측 —
2026-09-03 기준 10개, 소스/데이터 직접 스캔이라 import 그래프로는 선택되지 않는 가드들)만
돌리며, (3) `flutter build web`을 생략한다. `assets/**`·`lib/l10n/**`·`pubspec*`·
`analysis_options.yaml`·`test/goldens/**`·플랫폼 폴더가 바뀐 PR은 import 간선이 못 지키므로
전체 suite로 되돌아간다. `main` push와 `workflow_dispatch`는 예전처럼 전체 suite + web 빌드다.
즉 PR에서 초록이어도 merge 뒤 main run이 최종 그물이며, 선택기 오류는 fail-open(전체)이다.

- 의존 범위를 확신할 수 없는 교차 계층 변경이나 명시적 최종 전체 점검만 `task=full`.
- 골든 기준선을 실제로 교체할 때만 `task=regenerate-goldens`; 일반 CI와 중복 실행되지 않는다.
- 같은 SHA의 자동 run과 수동 run을 둘 다 만들지 않는다. 새 코드 변경 없이 재시도할 때는
  전체 재실행 대신 실패한 잡만 재실행한다.
- 같은 브랜치의 오래된 run은 `concurrency`가 취소한다. 실패 diff는 3일, 재생성 골든은
  7일만 보관한다.
- **골든 PNG 비교**(`matchesGoldenFile`)는 `test/goldens/` 하위 테스트와 CAPTURE 플래그
  게이트 증거 테스트(`sori_stage_visual_evidence_test.dart`)에만 둔다 — 그 밖의 위치에
  golden 위젯을 새로 추가하지 않는다(§GOLDEN-1, 2026-09-03).
- **UI 루트 증거**(`docs/screenshots/`): Today/Lernen/Spiele/Hanok/Gye 루트의 레이아웃·
  타이포·헤더를 바꾼 PR은 `flutter test --update-goldens
  --dart-define=CAPTURE_SORI_STAGE_EVIDENCE=true test/sori_stage_visual_evidence_test.dart`로
  재생성해 같은 PR에 동반 커밋한다. 플래그는 반드시 `--update-goldens`와 짝(없으면 비교
  모드). 육안 증거이지 CI 비교 게이트가 아니므로 로컬(Windows/macOS) 생성 허용 —
  `test/goldens/` Linux 정본 규칙과 다르다. `docs/screenshots/**`는 파일 종류와 무관하게
  app CI를 깨운다(§LAYOUT-4, 2026-09-03).

---

## 금지 사항

- `dist/`, `build/` 내부 직접 편집 금지
- `--no-verify` git hook 우회 금지 (Jin 명시 요청 없이)
- 커밋/푸시는 Jin이 명시적으로 요청할 때만
- `palette_variant` 외 Remote Config 키 임의 추가 금지

---

## 지속 메모리 (구 memory/ 통합 — 세션 간 유지되는 사실)

### android-video-decoder-reclaim

---
name: android-video-decoder-reclaim
description: "2026-07-31 log audit disproved the earlier deterministic 2+ decoder ceiling claim; v2.0.1 uses one global video lease as a defensive ownership policy, with physical release verification pending MIUI installation approval"
metadata:
  node_type: memory
  type: project
  originSessionId: 0750265c-14ec-4416-add7-420b1a03289d
---

**정정 (2026-08-01):** 이 항목의 초기 결론은 실측 로그로 반박됐다. **M2101K6G / Redmi Note 10 / Snapdragon 678 / Android 12 / MIUI**, adb id `9053622f`에서 동시 player init이 최대 5개인 구간도 코덱 오류 없이 관측됐다. `MediaCodec: keep callback message for reclaim`은 오류를 동반하지 않는 debug 로그라 단독으로 강제 회수의 증거가 아니다. 따라서 “두 개 이상을 재생할 수 없다”나 “하나가 하드웨어 한계”라고 주장하지 않는다.

**현재 정책:** `video_player` controller의 수명은 전역 `VideoLeaseCoordinator`가 단일 소유한다. `TigerStageVideo`, `TigerGreetClip`, `CharacterClipPlayer`, `SoriPosterLoop`, `_IntroVideo`는 가시성·route·앱 생명주기에 따라 lease eligibility만 보고한다. 자연 종료·lease 회수·초기화 실패·dispose 예외 뒤에도 다음 후보가 진행되도록 하며, 이는 관측되지 않은 하드웨어 한계를 전제하는 우회가 아니라 누수와 경쟁을 피하는 방어적 소유권 정책이다.

**검증 경계:** 소스 게이트와 lease 테스트는 통과했지만, release APK의 실제 Redmi cold-start·영상 경로·logcat은 MIUI가 `INSTALL_FAILED_USER_RESTRICTED`로 설치를 취소해 아직 완료되지 않았다. 설치 승인 뒤에만 기기 동작을 주장한다. 상세는 `docs/ADR-001-video-decoder-budget.md`.

### cloze-shared-prompt-widget

---
name: cloze-shared-prompt-widget
description: Cloze/daily-challenge screens share lib/widgets/sori/cloze_prompt.dart
metadata:
  node_type: memory
  type: reference
  originSessionId: 6bad5992-9e0d-444b-bfb6-40537e8ed513
---

`daily_challenge_screen.dart`와 `cloze_game_screen.dart`는 문제 카드·선택지 UI가 동일 쌍둥이다. 2026-07-31부터 그 공통 블록은 **`lib/widgets/sori/cloze_prompt.dart`** 공유 위젯으로 추출됨:

- `ClozePromptCard` — 한국어 빈칸 문장 + `Text.rich` 번역(정답 단어 인라인 강조) + TTS.
- `ClozeOptionsList` — `LayoutBuilder`+`ConstrainedBox(minHeight)`+`IntrinsicHeight`+`Column(spaceEvenly)`로 선택지를 화면 하단까지 균등 분산(빈 하단 제거·큰 글자 스크롤 폴백).
- 순수함수 `splitEmphasis(sentence, gloss)` — 문장에서 뜻 단어를 대소문자 무시 부분일치로 찾아 강조 구간 분할(테스트 `test/cloze_prompt_test.dart`).

**How to apply:** cloze/데일리챌린지 UI를 바꿀 땐 두 화면을 각각 고치지 말고 이 공유 위젯 한 곳을 수정. 정답 단어의 독일어/영어 뜻은 별도 필드가 아니라 **런타임 조회**로 얻는다 — `DataLoader.loadVocab()`로 `Map<String,Vocab>` 만들고 `vocab[item.answer]?.translationFor(lang)`(wordle_screen과 동일 패턴). cloze.json에는 뜻 필드 없음. 관련: [[jin-no-ios-style-badges]].

### jin-no-ios-style-badges

---
name: jin-no-ios-style-badges
description: Jin dislikes iPhone-style badge/pill UI chrome; prefers in-content emphasis
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6bad5992-9e0d-444b-bfb6-40537e8ed513
---

Jin은 iPhone풍 배지/필(둥근 pill 라벨, "칩" 강조 요소) UI를 싫어한다. 2026-07-31 Cloze 화면에서 정답 단어를 알려줄 때 "찾는 단어: X" 강조 배지를 제안하자 "배지 이미지 어떻게할건데?? 아이폰에서 쓰는것같은거 하려면 집어치워"라며 거부 → 대신 **독일어 문장 텍스트 안에서 해당 단어만 굵게·색으로 강조**하는 방식을 택함.

**Why:** 앱 화풍은 "Faceted Minhwa" 한옥/단청 정체성이고, Jin은 iOS 시스템풍 요소가 이질적이라고 느낀다. 강조는 별도 UI 크롬을 얹기보다 콘텐츠(텍스트) 자체에서 하는 걸 선호.

**How to apply:** 무언가를 강조/안내할 때 배지·필·칩을 새로 얹기 전에 **기존 텍스트/콘텐츠 내 인라인 강조**(fontWeight, 색, `Text.rich`)로 해결 가능한지 먼저 고려. 배지형 UI가 꼭 필요하면 제안 전 Jin에게 확인. 관련 작업: [[cloze-shared-prompt-widget]].

## graphify — 운영 규칙 바이블

이 저장소의 지식 그래프는 `graphify-out/` 에 있다 (45K 노드, god node·커뮤니티·교차파일 관계).
**이 섹션이 graphify 관련 단일 출처다.** `.gitignore`·`.claude/settings.json` 의 훅이 이 규칙을 강제한다.

### 원칙

> **비싼 것만 커밋한다. 큰 것은 재생성한다.**

graphify 산출물은 크기와 가치가 반대다. 큰 것은 전부 `graphify update .` 로 **무료** 복원되고,
복원 불가능한 것은 전부 작다. 그래서 크기가 아니라 **재생성 가능성**으로 가른다.

### 3계층 — 무엇을 커밋하는가

| 계층 | 대상 | 크기 | 판단 근거 |
|---|---|---|---|
| **커밋** | `.graphify_labels.json(.sig)` | 55 KB | LLM 커뮤니티 이름. 재생성에 **API 비용** |
| | `cache/semantic/` | 1 MB | LLM 의미 추출 (154개 파일분). **복원 불가** |
| | `wiki/` | 5 MB | LLM 생성 |
| | `GRAPH_REPORT.md`, `manifest.json` | 0.9 MB | 클러스터링 결과·증분 갱신 원장 |
| **무시** | `graph.json`, `graph.html` | 43 MB | AST 파생물. 소스가 있으면 무료 복원 |
| | `cache/ast/` | 278 MB | 콘텐츠 해시 캐시. 미스는 재추출로 무해 |
| | `YYYY-MM-DD/` 스냅샷 | ~40 MB/개 | `graph.json` 전체 사본. git 히스토리와 중복 |
| | `.graphify_root` | 0 KB | 로컬 절대경로. 머신·워크트리마다 달라 충돌원 |
| **삭제** | `graph.json.bak-*`, 구버전 `cache/ast/v*` | — | 잔해 |

**진짜 축적은 ~7MB 짜리 "커밋" 계층에 있다.** 라벨과 semantic 캐시가 남아 있으면
그래프를 새로 빌드해도 커뮤니티 이름과 의미 추출을 **무료로 다시 입힌다.**

### 세션 북엔드 — 무엇이 강제하는가

| 시점 | 동작 | 강제 주체 |
|---|---|---|
| 조회 시 | `graphify query` 먼저, 그 다음 grep | `PreToolUse` → `graphify hook-guard` |
| 세션 시작 | `graph.json` **없을 때만** 생성 | `SessionStart` 훅 |
| 세션 종료 | `graphify update .` → `graphify_prune.sh --apply` | `Stop` 훅 |

세션 시작에 재빌드하지 **않는** 이유: 45K 노드 재빌드가 세션 시작을 막는다. 갱신은 종료 시점에 몰아서 한다.
종료 훅이 update 와 prune 을 **한 쌍으로** 묶는 이유: 떼어놓으면 축적만 되고 정리가 빠진다 (아래 "왜" 참조).

### 조회 규칙

- 코드베이스 질문은 `graphify query "<질문>"` 이 먼저다. 관계 추적은 `graphify path "<A>" "<B>"`,
  개념 하나는 `graphify explain "<개념>"`. 스코프된 부분그래프라 `GRAPH_REPORT.md` 통독이나 raw grep 보다 훨씬 싸다.
- 넓은 탐색은 `graphify-out/wiki/index.md`. `GRAPH_REPORT.md` 는 전체 아키텍처 리뷰가 필요할 때만 읽는다.
- `graphify-out/` 이 dirty 한 건 정상이다 — 훅과 증분 갱신의 결과다. dirty 를 이유로 graphify 를 건너뛰지 않는다.
  건너뛸 수 있는 경우는 그래프 자체가 낡았거나 틀렸을 때, 또는 Jin 이 쓰지 말라고 할 때뿐이다.
- `/graphify` 를 입력하면 설치된 graphify 스킬을 먼저 따른다.

### 정리

```bash
tool/graphify_prune.sh            # dry-run — 무엇을 지울지만 표시
tool/graphify_prune.sh --apply    # 실제 삭제 (Stop 훅이 이걸 부른다)
```

`GRAPHIFY_KEEP_SNAPSHOTS`(기본 2), `GRAPHIFY_CACHE_MAX_AGE`(기본 30일)로 조절한다.
스크립트는 "커밋" 계층을 **절대 건드리지 않는다** — 수정 시 이 불변식을 깨지 말 것.

### 하지 말 것

- **`graph.json` 을 커밋하지 않는다.** 재빌드마다 노드 순서·ID 가 흔들려 델타 압축이 안 잡힌다.
  이걸 81커밋 쌓은 결과가 packed 3.7GB 짜리 `.git` 이다.
- **`.gitignore` 에 `graphify-out/cache/` 를 통째로 넣지 않는다.** `cache/semantic/` 까지 삼킨다.
  무시 대상은 항목별로 명시한다.
- **`/graphify --update` 를 쓰지 않는다.** 에이전트 ~900개가 뜬다. 갱신은 `graphify update .` (AST-only, 무료).
- 날짜 스냅샷을 백업으로 신뢰하지 않는다. 그래프의 이력은 소스의 git 히스토리가 갖는다.

### 왜 (2026-09-09)

graphify-out 전체가 추적 중이었고 `.gitignore` 항목이 없었으며 graphify CLI 에 prune 이 없었다.
정리 주체가 아예 없어 세션마다 순증만 했다 — **950MB, 추적 4,433개, 상시 변경 372개, `.git` 3.7GB.**
캐시가 콘텐츠 해시 이름이라 append-only 인 것, 날짜 스냅샷이 40MB 사본인 것이 증가원이었다.
정리 후 로컬 437MB, 추적 4,433 → 1,105개, `.git` 증가 세션당 40MB → 0.
로컬이 0 에 가까워지지는 않는다 — `cache/ast` 278MB 는 update 를 가속하는 실사용 캐시라
30일 미접근분부터 순차 삭제된다. `update` 마다 커밋 계층 4개(`.graphify_labels.json`(.sig),
`GRAPH_REPORT.md`, `manifest.json`, 합계 ~1MB)가 dirty 해지는데 이건 정상이고 실제 작업
커밋에 얹어 함께 커밋한다. 이전의 세션당 40MB 대비 1/40 이다.
히스토리에 이미 박힌 3.7GB 는 남아 있고,
줄이려면 `filter-repo` + force-push 가 필요하다 (원격 `origin`·`ci`·`archive` 3개가 걸려 별건).

## Einleitung·Spielprofil CTA 원본

- 기본 글자 크기의 버튼은 글자까지 완성된 원본 PNG 한 장을 표시한다. 청동판 기준은 `assets/illustrations/cta_masters/bronze.png`, 독일어 금색 Weiter는 `assets/illustrations/cta_masters/gold-weiter.png`이다.
- 새 화면은 `SoriCtaFace`에서 중앙 이미지 목록을 조회한다. 같은 문구·형태가 있으면 그 파일을 재사용한다. 청동판이나 양각 글자를 Figma, Flutter, 그림 스크립트로 다시 만들지 않는다.
- 새 문구에 이미지가 필요하면 동일한 무문자 원본과 기존 완성 PNG를 참조해 ImageGen으로 문구 하나당 한 번 제작하고 공통 목록에 등록한다. 화면을 잘라 쓰지 않는다. 시스템 글자 확대는 읽을 수 있는 네이티브 텍스트를 유지한다.
- 원본 해시, 등록된 이미지와 접근성은 `flutter test test/cta_plaque_test.dart`로 검사한다.
