# KP01~KP30 → 13단계 재편 설계서

> 결정(Jin, 2026-11-27): **KP를 13단계로 재편한다.** 이유: 학습자에게 "지금 어느 레벨에서 무엇을 배우는지"를 정확히 보여 주려면, 데이터 단위와 화면 단위가 정본의 13단계와 같아야 한다.
> 기준: 정본 v0.1(이 폴더), origin/main `878450230`.

## 2026-12-02 현재 위치와 다음 원고

12월 2일 다시 확인한 GitHub main은 `1a3f71bdd`다. 교육과정 원본은 Claude의 `5ed4ffdb0`에서 출발했다. 아래 어휘 연결과 학습량 수정본은 W1이 병합된 `76c55a71e` 기준의 `merkmal/course-lessons-20261202` 작업본에 있다. 이 작업본의 어휘 CSV와 W1 최종표 6개가 최신 main과 일치한다.

| 확인한 대상 | 내용과 근거 |
|---|---|
| 13단계 설계 | 입문과 1-1~6-2의 주제·단원·목표를 문서로 만든 커밋이 #504를 통해 main에 들어갔다. 입문 9단원 커밋의 작성자와 커미터는 Codex이고 Claude가 공동저자다. 초안 제안 순서는 Git에서 알 수 없다. [9단원 커밋](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/commit/857119b0a998227a5cea38520742529965c447c6) · [#504](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/504) |
| 기존 어휘 검수 W1 | A1~C2가 main에 들어갔다. B2 결과 파일도 #505에 있다. #503과 #507은 열려 있고 두 PR의 최종 파일 트리는 같다. #503 본문에 명시된 어휘 ID 9개의 CSV 행을 각각 비교해 모두 main과 같음을 확인했다. [#503](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/503) · [#505](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/505) · [#507](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/507) |
| main에서 여는 학습 | 입문은 `hangul_foundation.json`의 F01~F14로 열린다. 이후 `learning_phases.json`의 KP01~KP30과 `phase_tasks.json`을 읽는다. 훈민정음 도입 화면을 구현한 #506은 열려 있으며 Analyze & Build와 TTS function security 검사가 실패했다. 같은 화면을 다루는 #502도 열려 있다. [#506](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/506) · [#502](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/502) |
| 스토어 | 12월 2일 독일·한국 공개 Google Play 페이지의 등록명은 Hangul Sori - Learn Korean, 표시 업데이트일은 모두 2026년 11월 3일이다. 11월 27일 GitHub 검증 기록은 Play 내부 트랙 버전 코드 8757의 게시를 확인했다. Apple 공개 조회에서 iOS 번들 ID의 독일·한국 결과는 0건이었다. 공개 페이지에서 설치 빌드의 Git SHA나 TestFlight 배포 상태는 확인되지 않았다. [독일 Google Play](https://play.google.com/store/apps/details?id=com.sujinarin.ko_lernen_app&gl=DE) · [한국 Google Play](https://play.google.com/store/apps/details?id=com.sujinarin.ko_lernen_app&gl=KR) · [Apple 공개 조회](https://itunes.apple.com/lookup?bundleId=com.sujinarin.koLernenApp&country=de) · [내부 트랙 검증 기록](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/actions/runs/46071321077) |

기존 W1 검수는 어휘 표제어와 예문에 해당한다. main의 `docs/data/naturalness_v2`에는 A1~C2 여섯 단계의 W1 최종 CSV가 있다. 전체 프로그램은 시나리오(W2), 듣기(W3), 스몰토크(W4), 단계 과제(W5), 문법·발음 등(W6), 음성(W7)도 별도로 둔다. W1 병합 기록만으로 이 여섯 영역의 전수 검수 완료를 확인할 수 없다. [자연스러움 검수 계획](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/blob/76c55a71e803927755f4952fa4949765d054d727/docs/plans/2026-11-25-content-naturalness-program.md)

별도 인쇄 교재인 `docs/textbook_project/pilot_1A`에도 1~8단원의 학습 자료가 있다. 그 교재의 1단원은 ‘첫 인사와 다시 묻기’이고, 이번 13단계 정본의 1-1 U01은 ‘자기소개’다. 재사용할 때는 기존 활동의 미션과 요구 문법을 먼저 비교한다. [기존 독일어 인쇄 교재 1단원](../../textbook_project/pilot_1A/unit01/STUDENT_DE.md)

### 어떤 수업을 다듬었나

- **입문**은 세종의 창제 목적과 훈민정음 이야기로 시작한다. 배운 이야기를 되짚고 ㅁ과 ㅏ로 **마**를 함께 만든다. U1에서 모음 자리를 익히고 U2에서 **나무**를 혼자 읽는다. U2 뒤 첫 누적 복습은 조립·듣기·받아쓰기·독립 읽기 네 문항에 정답·모델과 한국어·독일어·영어 피드백이 있다. 읽기 목록 101개와 단원별 전이 예제 9개는 앞선 작업에서 이어받았다. [첫 수업과 누적 복습](lessons/L00_U01_U02.md)
- **1-1 첫 단원**은 기존 자기소개 미션에서 출발한다. 소피와 크리스티안이 만나는 장면에서 이름을 묻고 답한 뒤 아린·현우·마리아의 가상 카드로 연습한다. 직접 쓰는 문법은 `이다`와 `은/는`이다. ‘의사’는 직업 뜻이 1급인 것을 확인했다. 한국어 표현·선택지·역할극·열린 답 기준을 원고에 모았다. [1-1 첫 수업](lessons/L01_U01.md) · [기존 1-1 열 단원](L01_1-1.md)
- 어휘·문법 급수는 국립국어원 2017 목록, 기술별 성취기준은 문체부 2020 고시, 반단계 배열은 세종 교재 단원표와 대조한다. A1~C2 표기는 앱의 대응표다. 단원별 미션·인물·예문은 한글소리용이다. [근거 자료와 사용 범위](README.md) · [한국어 표준 교육과정 고시](https://www.mcst.go.kr/site/s_data/ordinance/instruction/instructionView.jsp?pSeq=2723)

### W1 어휘를 수업에서 참조하는 방법

#503 본문에 명시된 어휘 ID 9개의 전체 CSV 행을 PR 끝 커밋 `6bad16e41`, 최신 main, 두 작업본에서 비교했다. main과 이 세션 작업본은 9개 모두 일치했다. Claude 교육과정 작업본의 기존 CSV는 ‘칫솔’ 1개만 일치했다. #503의 첫 부모 `c77b24808`은 #505 병합 커밋의 조상이며 #503의 마지막 병합 커밋 자체는 현재 main의 조상이 아니다. 9번 ‘문 닫기’는 PR 설명상 문장 유지 결정이다. [#503](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/503) · [#505](https://github.com/Sujin-Arin-DataWorld/ko_lernen_app/pull/505)

현재 어휘 CSV 3,352개 ID 중 W1 최종표 6개에 실린 고유 ID는 2,952개다. A1 735개, A2 455개, B1 650개, B2 560개, C1 288개, C2 264개다. 나머지 400개는 보강 배치 31·32·33·34·42·43·45의 `merged` 명세가 참조하는 CSV에서 같은 ID를 찾았다(A2 336개, B1 64개). 이 대조로 각 항목의 개인별 검토 이력이나 청취 결과까지 판정할 수는 없다. [W1 최종표](../../data/naturalness_v2) · [보강 배치 원본](../../../tools/content_factory/drafts)

새 교재 데이터는 #503의 9개 예문을 단원별 참고 예문으로 연결한다. 예를 들어 ‘영화를 봐요’는 1-1 U03, ‘봄에는 일교차가 커서 겉옷이 필요해요’는 2-1 U06에 연결한다. ‘일교차’는 ID 접두사가 A1이어도 현재 CSV의 등급은 A2다. 생성기는 한국어·독일어·영어 예문을 포함한 행 전체의 해시를 대조한다. 추가로 101개 일반 단원 중 98개에서 W1 표제어와 단원 핵심 어휘의 철자가 일치하고 현재 앱 등급이 해당 단원 등급 이하며, 같은 철자의 다른 앱 행이 없는 후보를 찾았다. 뜻과 예문 문법이 실제 미션에 맞는지는 후보별 편집 검토 사항이다. [9개 예문의 연결 근거](w1_followup_refs.csv) · [현재 어휘 원본](../../../assets/data/korean_vocab.csv)

### 단계별 수업 분량과 기존 과제 수

**편집 기준안**으로 일반 단원마다 ‘이해하기’와 ‘직접 말하거나 쓰기’를 한 번씩 확인한다. 2회는 단원의 대표 미션 점검 수다. 설명·모델 대화·연습·복습, 개별 점검 안의 하위 질문, 소요 시간은 별도로 본다. 입문 9단원은 훈민정음 이야기, 자모 조립·듣기·읽기·받아쓰기와 자체 관문이 있어 이 표에서 제외했다. 1-1~6-2의 단원 수는 기존 교재의 주제와 미션 구분을 따른다.

| 단계별 원고 | 단원 | 이해 점검 | 표현 점검 | 기존 과제 | 단원당 기존 과제 범위 |
|---|---:|---:|---:|---:|---:|
| [1-1](lessons/workbooks/L01.md) | 10 | 10 | 10 | 44 | 0~11 |
| [1-2](lessons/workbooks/L02.md) | 8 | 8 | 8 | 100 | 8~20 |
| [2-1](lessons/workbooks/L03.md) | 7 | 7 | 7 | 51 | 3~14 |
| [2-2](lessons/workbooks/L04.md) | 7 | 7 | 7 | 91 | 7~21 |
| [3-1](lessons/workbooks/L05.md) | 7 | 7 | 7 | 80 | 2~20 |
| [3-2](lessons/workbooks/L06.md) | 7 | 7 | 7 | 87 | 4~26 |
| [4-1](lessons/workbooks/L07.md) | 7 | 7 | 7 | 74 | 4~18 |
| [4-2](lessons/workbooks/L08.md) | 7 | 7 | 7 | 86 | 4~28 |
| [5-1](lessons/workbooks/L09.md) | 10 | 10 | 10 | 75 | 4~16 |
| [5-2](lessons/workbooks/L10.md) | 10 | 10 | 10 | 70 | 2~21 |
| [6-1](lessons/workbooks/L11.md) | 10 | 10 | 10 | 58 | 4~9 |
| [6-2](lessons/workbooks/L12.md) | 11 | 11 | 11 | 86 | 0~58 |
| **합계** | **101** | **101** | **101** | **902** | |

첫 집필 시점에는 202자리 가운데 원고 32개, 기존 후보 52개, 미작성 118개였다. 이후 85단원에 지문·이해·표현 점검을 집필했다. 현재 101단원 모두 두 점검에 응답 예와 피드백이 있다. [13단계 교재 목차](lessons/README.md)

**편차가 생긴 이유.** 1-1에는 문법 목표가 있는 과제 30개와 다른 과제 14개, 1-2에는 각각 78개와 22개가 배정됐다. 문법 과제는 목표 문법이 처음 등장한 단원으로 모인다. 예컨대 6-2 U11에 옛 문체 문법이 집중되어 기존 과제 58개가 모였다. 이 단원에서 학습자는 옛 대사의 관계와 말투를 해석하고 현대어로 바꾼다. 기존 902개 ID는 여전히 연습 자료로 보존한다. 기본 점검표는 실측 수업 시간과 졸업 요구량이 아니다.

기존 과제가 0개인 1-1 U06(가격·층수)과 6-2 U01(문화 간 소통)·U04(시장과 규제)·U05(마음의 건강과 사회)·U06(지속 가능한 식탁)에는 지문, 이해 질문, 말하기나 쓰기 과제, 응답 예시, 세 언어 피드백을 작성했다. 6-2의 자료는 수업용 가상 사례다. 다른 열 반단계에서도 각 한 단원씩 골라, 1-2의 주말 계획부터 6-1의 성격 유형 일반화 비판까지 같은 두 점검으로 난도 차이를 비교할 수 있게 했다. [열다섯 단원의 실제 문항](mission_check_samples.json)

712개 과제는 학습 목표로 지정된 문법에서, 나머지 190개는 원문과 단원 미션에서 배정했다. 문법 목표 336개에는 각각 키가 있다. 이 중 `G2:-은3`, `G3:-거든1`, `G6:-거들랑2`, `G6:-게4`, `G6:-던가2`는 2-2 U03, 3-2 U07, 6-2 U02·U11·U09에 해당 뜻의 예문, 대조 질문, 해설을 실었다. 장면을 바꾸도록 표시한 과제는 65개다. 기존 과제가 하나도 연결되지 않은 일반 단원은 1-1 U06(가격·한자어 숫자), 6-2 U01·U04·U05·U06이다. [단원별 배정 데이터](../../../assets/data/course_levels.json) · [190개 의사소통 과제](skill_task_placement.csv)

190개 과제의 한국어 연습·평가 지문, 문항, 보기, 허용 답, 피드백을 검사했다. 보고서는 과제·범주별로 검출된 첫 사례의 필드와 원문을 남긴다. 예를 들어 `KP01:speaking:01`의 ‘상대의 이름을 못 들었어요’는 **연습 안내**에 있는 과거형이다. 1-1 활동을 유지하려면 안내를 학습자 언어로 바꾸고 한국어 응답은 현재형으로 둔다. `KP02:speaking:01`은 학습자가 과거와 이유를 말하는 과제로 1-2 U07에 배정했다. 이름 ‘지수’를 통계 용어 ‘지수’로 읽는 것처럼 자동 검출에는 동음이의어 오탐이 있다. 표에서 빈 칸은 해당 검출기가 찾은 사례가 없었다는 뜻이다. [문항·필드별 검토표](skill_task_level_review.csv)

### 집필 우선순위와 완료 기준

| 순서 | 원고 | 집필 완료 기준 |
|---|---|---|
| 1 | 필수 한글 이야기와 L00 | 마를 처음 조립하고 U1~U9를 차례로 읽는다. 복습 네 묶음과 졸업 문항의 지시·답·피드백을 준비한다. |
| 2 | 1-1~2-2 | 32단원 모두에서 학습자가 이해한 내용과 직접 말하거나 쓴 내용을 각각 확인한다. 네 단계의 관문에 독립 과제를 둔다. |
| 3 | 3-1~4-2 | 28단원의 상황별 읽기·듣기와 말하기·쓰기를 짝짓고, 단계마다 관문을 둔다. |
| 4 | 5-1~6-2 | 41단원에서 근거 판단, 장르와 독자에 맞는 표현을 확인한다. 네 관문과 문법 동형어 용례를 검토한다. |
| 5 | 교재 대조 | 단원 101개와 대표 점검 202개의 대응, 문항과 정답, 선행 자모, 기존 과제 902개의 배정과 W1 참조를 검사한다. |

### 후속 검토와 앱 연결

1. **입문 원고**는 U3~U9의 실제 활동과 나머지 복습 세 묶음까지 연결한다. 졸업 읽기에서는 낱말 10개 중 5개에 받침이 있다. 받아쓰기 8개와 소리 구별 6개 뒤에는 간판 읽기와 열린 이름 쓰기가 온다.
2. **일반 단원 원고**는 가격과 수량을 말하는 1-1에서 출발해 6-2의 학술 에세이와 전문 기사 매개까지 이어진다. 단계별 관문은 기존 902개 연습과 별도로 작성했다. 학습자가 실제로 듣고 쓰거나 말하는지 수업에서 확인해야 한다.
3. **편집 검토**에서는 안내 문장의 난도와 실제 산출 난도를 구별한다. 독일어·영어 지시를 고른 학습자도 같은 자료와 판정 기준으로 과제를 풀 수 있어야 한다. 각 단원의 목표 어휘·문법과 열린 답의 수용 범위는 급수표만으로 확정할 수 없다.
4. **앱 전환**은 승인 목업과 Figma에서 실제 학습 흐름을 대조한 뒤 연결한다. #502·#506 및 기존 Figma 이식 작업의 변경 파일을 먼저 비교한다. 기기에서 신규 진입, 중간 저장 복귀, F01~F14 이수자와 진단 통과자의 진도, 졸업 후 1-1 진입, 양 플랫폼 음성 재생을 검증한다. 공개 배포 확인에는 대상 트랙과 빌드 식별자가 필요하다.

교재 최신성은 `python tool/build_course_workbooks.py --check`로 검사한다. 나머지 검증은 저장소 루트에서 `python docs/curriculum/level_canon/build_intro_catalog.py --check`, `python tool/build_course_levels.py --check`, `python tool/test_build_course_levels.py`를 실행한다. 필드별 검토표는 `python tool/audit_course_level_placement.py --output docs/curriculum/level_canon/skill_task_level_review.csv`로 다시 만든다. 어휘 검출은 실행한 브랜치의 사전과 검사기를 따른다.

## 1. 바뀌는 것과 그대로인 것

| 구분 | 지금 | 재편 후 |
|---|---|---|
| 학습자에게 보이는 단위 | Hangul-Start 14수업 + KP01~KP30(A1.1~C2.6) | **L00 입문 + L01 1-1 ~ L12 6-2** (13개), 일반 반단계마다 7~11단원, 입문 9단원 |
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
4. **공백:** 첫 계산에서 1-1의 문법 키 과제는 30개였다. 의사소통 등 14개를 포함해 기존 과제 44개를 배정했고, 기존 과제가 없던 가격·층수 단원에도 새 미션을 집필했다. 1-1은 현재·단문을, 1-2는 지난 일 말하기를 다룬다.

## 3. 최초 설계 당시의 데이터 예시

아래는 초기에 제안한 스키마다. 현재 편집 원고는 `schemaVersion: 3`이며 단원에 `missionChecks`, 단계에 `gate`가 있다. 입문 원문은 `hangul_l00.json`을 참조한다.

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
- 기존 과제 902개는 각각 한 단원에 배정한다. 목표 문법 키가 있는 712개는 키의 도입 반단계를 확인하고, 나머지 190개는 지문과 요구 산출을 별도로 검사한다. 336개 문법 키의 단원 배정을 검증한다. 개별 문장의 자연스러움과 학습자가 느끼는 난도는 편집 검토와 수업에서 확인한다.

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
