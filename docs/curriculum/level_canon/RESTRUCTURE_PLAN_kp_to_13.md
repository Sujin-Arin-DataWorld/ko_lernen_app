# KP01~KP30 → 13단계 재편 설계서

> 결정(Jin, 2026-11-27): **KP를 13단계로 재편한다.** 이유: 학습자에게 "지금 어느 레벨에서 무엇을 배우는지"를 정확히 보여 주려면, 데이터 단위와 화면 단위가 정본의 13단계와 같아야 한다.
> 기준: 정본 v0.1(이 폴더), origin/main `878450230`.

## 1. 바뀌는 것과 그대로인 것

| 구분 | 지금 | 재편 후 |
|---|---|---|
| 학습자에게 보이는 단위 | Hangul-Start 14수업 + KP01~KP30(A1.1~C2.6) | **L00 입문 + L01 1-1 ~ L12 6-2** (13개), 레벨마다 단원 8~11개 |
| 레벨 정의 파일 | `assets/data/learning_phases.json` | 새 파일 `assets/data/course_levels.json` (레벨 → 단원 → 과제 ID) |
| 과제 본문 | `assets/data/phase_tasks.json` 902개 | **그대로.** 과제 ID(`KP01:grammar:01` 등)는 바꾸지 않는다. TTS·검수 해시 사슬·학습 기록이 ID에 묶여 있기 때문이다 |
| 입문 | `hangul_foundation.json` F01~F14 | L00 정본대로 새로 짠다(한글 이야기 + U1~U9 + 관문) |
| 학습 기록 | 과제 ID 단위 | 그대로. 레벨·단원 완료율만 새 지도에서 다시 계산한다 |

**과제 ID를 유지하는 이유:** ID를 바꾸면 TTS 파일명, `kp0N_review.json` sha, `objective_links.json` taskHash, 문맥 근거 해시, 사용자 진도가 줄줄이 깨진다. 새 파일에서 기존 ID를 **가리키기만** 하면 위험이 가장 작다. `KP` 접두사는 내부 식별자로만 남는다.

## 2. 과제 재배치 규칙

902개 과제를 13단계에 다시 놓는다.

1. **문법 키가 있는 과제(712개):** `requirementKeys`의 G키를 `grammar_allocation.csv`에서 찾는다. 가장 높은 반단계로 보낸다. 시험 계산 결과는 아래와 같다.

   | 1-1 | 1-2 | 2-1 | 2-2 | 3-1 | 3-2 | 4-1 | 4-2 | 5-1 | 5-2 | 6-1 | 6-2 |
   |---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
   | 30 | 78 | 44 | 58 | 68 | 68 | 72 | 66 | 58 | 58 | 46 | 66 |

2. **문법 키가 없는 과제(190개, 의사소통·장르·듣기 과제):** 우선 원래 KP가 속한 반단계로 보낸다(KP01~02→1-1 같은 대응표, GAP_REPORT §1). 그다음 과제 문장에 쓰인 문법이 그 반단계를 넘는지 스캐너로 검사해 넘으면 뒤로 민다.
3. **단원 배정:** 레벨 파일의 단원 흐름표(예: 1-1의 10단원)에 따라 과제를 단원에 넣는다. 과제의 주제와 단원 미션이 맞는지는 사람이 검수한다.
4. **공백:** 단원에 과제가 없거나 정본 Can-do를 받치는 과제가 없으면 "작성 필요"로 표시한다. 1-1은 30개뿐이라 공백이 가장 크게 드러날 것이다. 정본의 1-1은 현재·단문 단계라서, 지금 KP01~02에 있던 과거·부정 과제는 1-2로 넘어간다.

## 3. 새 데이터 모양 (`course_levels.json`)

```json
{
  "schemaVersion": 1,
  "canonRef": "docs/curriculum/level_canon@<commit>",
  "levels": [
    {
      "id": "L01", "display": "1-1", "sejong": "1A", "niklGrade": 1, "cefrLabel": "A1",
      "title": {"ko": "첫 문장", "en": "...", "de": "..."},
      "canDo": [{"id": "L01.cd1", "ko": "처음 만난 사람에게 인사하고 이름·나라·직업을 소개할 수 있다.", "en": "...", "de": "..."}],
      "units": [
        {"id": "L01.U01", "mission": {"ko": "자기소개"}, "canDoIds": ["L01.cd1"],
         "grammarKeys": ["G1:이다", "G1:은1"], "taskIds": ["KP01:grammar:01"], "status": "complete|partial|needs_authoring"}
      ],
      "gate": {"taskIds": []}
    }
  ]
}
```
- 빌더 `tool/build_course_levels.py`가 레벨 정본(md)의 Can-do·단원표, `grammar_allocation.csv`, `phase_tasks.json`을 읽어 이 파일을 만든다. 손으로 고치지 않는다.
- 감사 테스트: 모든 과제가 정확히 한 단원에 있다. 단원 과제의 문법은 그 레벨의 반단계를 넘지 않는다. 336개 문법은 모두 어딘가에서 가르친다.

## 4. PR 순서

| PR | 내용 | 화면 변화 | 선행 |
|---|---|---|---|
| R0 | 정본 v0.1 (이 브랜치) — Jin 승인 | 없음 | – |
| R1 | `course_levels.json` + 빌더 + 감사 테스트. 기존 런타임은 그대로 둔다 | 없음 | R0 |
| R2 | 입문 L00 재작성: 한글 이야기, U1~U9, 관문. **목업 승인 먼저** (도식 7종, 단원 화면 순서) | 입문 전체 | R0 + 목업 승인 |
| R3 | 레벨 지도 화면: 13단계, 레벨 졸업 Can-do, 4축 진행. 5탭 동결을 지켜 기존 탭 안에 넣는다. **목업 승인 먼저** | 학습 탭 | R1 + 목업 승인 |
| R4 | 런타임 전환: 진도·배치고사·복습을 `learning_phases`에서 `course_levels`로 옮긴다. KP 표시(A1.1 등)를 없앤다 | 레벨 이름 | R1, R3 |
| R5 | 1-1·1-2 공백 작성: 정본 단원 미션별 과제(예: 1-1의 '-(으)세요' 단원, 숫자 두 체계 분리) | 콘텐츠 | R4 |
| R6~ | 2-1 이후 공백 작성, 어휘 반단계 배정(`vocab_allocation.csv`)과 B1+ 어휘 보강 배치, 발음 문장 재편 | 콘텐츠 | R4 |

## 5. 영향 범위 (origin/main grep)
- 런타임: `lib/services/learning_phase_catalog.dart`, `lib/services/phase_task_catalog.dart`, `lib/screens/learning_phases_screen.dart`, `lib/screens/phase_task_screen.dart`, `lib/screens/hangul_start_screen.dart`, `lib/main.dart`
- 테스트: `learning_phases_test`, `learning_phase_navigation_test`, `phase_task_*_test`, `hangul_start_flow_test`, `course_mastery_confirmed_placement_merge_test`, `asset_orphan_guard_test`
- 도구: `tool/build_learning_phase_catalog.py`, `tool/audit_learning_phases.py`, `tool/build_level_bible_tables.py`, `tools/content_factory/author_phase_*.py`(과제 작성기 — ID 규칙 유지)

## 6. 위험과 조율
- **입문 화면 겹침:** Codex가 `merkmal/hangul-start-20261124` 계열에서 입문 화면·진입 경로를 맡았던 기록이 있다. R2 전에 그 브랜치의 상태를 확인하고 겹치지 않게 한다.
- **5탭 동결:** 레벨 지도는 새 탭을 만들지 않는다.
- **배치고사·숙달 병합:** 지금은 CEFR·levelPhase 기준이다. R4에서 L01~L12로 옮기는 매핑 표가 필요하다(A1.1·A1.2 → L01, A1.3·A1.4 → L02 …).
- **용량:** 입문 도식은 SVG나 벡터로 만든다. AAB 상한 문제를 키우지 않는다.
- **실행 분담:** 설계와 판정은 이 세션이 맡고, 구현은 Sonnet 브리프로 넘긴다(timeout 600000, 전체 스위트는 통합 후 1회).
