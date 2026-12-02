# 한글소리 5탭 디자인 정본

2026년 12월 2일 승인한 다섯 탭의 레터링·모션을 [통합 시연](review/restore.py)에서 확인할 수 있다. [설치용 글꼴 15종](lettering/HangulSori-5Tab-Typefaces.zip)과 [탭·용도별 원본 51개](lettering/masters.json)는 한 벌이다. [원본과 새 문구 비교](lettering/Referenz-Neusatz.png)에서 두 방식의 결과를 볼 수 있다.

저장소 루트에서 아래 명령을 실행하면 `review-output`에 레터링 견본 `Schriftprobe.html`과 모션 시연 `HangulSori-Phase1.html`이 생긴다. Python 3.9 이상에서 실행되며 외부 패키지는 필요하지 않다. 두 파일은 단독으로 열 수 있고 생성 시 승인 원본의 SHA-256을 확인한다.

```sh
python design/canonical/five-tabs/review/restore.py review-output
```

앱이 읽는 [교육과정](../../../assets/data/course_practice_units.json)의 A1.1 세 번째 단원은 `L01.U03 · 뭐 해요?`다. Heute와 Lernen에서 함께 쓰는 시장 장면은 [디자인 시연 데이터](review/learning-bindings.json)의 `preview.market`이다. 새 교육과정으로 레벨별 천구의를 제작할 때 실제 단원 ID와 사용자의 저장된 진도를 연결한다.

| 승인 대상 | 열어볼 파일 | 사용 기준 |
|---|---|---|
| Heute 대표 UI | [Heute](screens/Heute.png) | 시장 장면, 한지 단원 카드, 원본 금색 Weiter, Bisher gelernt의 위치와 위계. 화면의 03과 수업명은 당시 예시다. |
| Lernen 책 | [현재 고화질 책](lernen/hd/Lernen-HD-registered.png) · [승인 당시 전체 화면](screens/Lernen.png) · [이전 책](lernen/Book.png) | 책 그림은 2048×3072 고화질 판을 기본으로 사용한다. 전체 화면은 여섯 콘텐츠, 아래 왼쪽 Lernpfad와 오른쪽 이어갈 단원의 배치 기준이다. |
| 수준과 번호 | [A1–C2 및 .1·.2](shared/levels/) · [숫자·책갈피](shared/controls/) · [승인 당시 01·02가 들어간 한지](review/fixtures/numbered-folios/) | 숫자·레터링의 외형을 보존한다. 단원 번호와 학습 기록 사이의 연결은 새 교육과정에 따른다. |
| 천구의 외형과 회전 | [최종 Blender 파일](globe/Lernpfad-constellations.blend) · [직접 굴려보기](review/Lernen-Lernpfad.html) · [기록 영상](review/Lernpfad-01-04.mp4) | Lernen 책 왼쪽 아래에서 연다. 별자리가 구 표면에 붙고, 수직·수평·사선 회전, 멈춤과 역방향 탐색에 따라 아래 한지가 바뀐다. |
| 한옥 V6 | [Mein Hanok](screens/Hanok.png) · [Gye](screens/Gye.png) · [Dancheong](screens/Dancheong.png) | 세 하위 탭을 함께 제시한 뒤 받은 “한옥탭은 통과”를 적용한다. Gye는 미가입 첫 방문 화면이다. 이 승인은 세 화면의 시각 구성에 해당한다. |

## 원본과 승인 근거

- Heute의 [제목 없는 전체 판](heute/approved-composition-base.png)과 [독립 Heute 레터링](heute/Heute-lettering.png)을 함께 보관한다. 시장 가판대와 Bisher gelernt는 판에 포함되어 있다.
- Lernen의 [콘텐츠 레터링](lernen/lettering/)은 독립 PNG다. [둘째 장](lernen/reference/second-page.png)은 이후 삭제를 요청한 Alle Stufen과 Zur Lektion이 남아 있는 배치 참고본이다.
- [공통 에셋](shared/)에는 사용자가 지정한 배경, 구름, 설정, 엽전, 달력, 네 아이콘이 담긴 원본 내비게이션 시트, 두 Weiter 원본, 승인된 Themenblatt가 들어 있다. 캡처에서 에셋을 잘라내지 않는다.
- 한옥의 [장면 원본](hanok/plates/)과 [하위 탭 레터링](hanok/lettering/)은 각각 ImageGen PNG다. V6 완성 화면은 당시 레이어와 화면 배치를 444×888, 배율 2로 다시 캡처했다. 세 PNG 모두 당시 기록과 파일 크기가 일치했다. Mein Hanok과 Gye는 당시 리뷰 JPEG와 대조한 영역의 RGB 오차가 0이었다. Dancheong은 당시 레이어와 파일 크기를 확인했다. [원래 리뷰 보드](hanok/evidence/v6-Lernen-Gye-Belohnungen-Hanok-review.jpg) · [검수 수치](hanok/evidence/recovery.json)
- 승인 근거는 2026-12-01 대화의 “heute 탭은 승인할게”, “lernen 대표 탭 ui 승인”, “2,1이런 숫자 에셋도 너무좋고, 승인”, “한옥탭은 통과”와 2026-12-02의 천구의·에셋 정본 승격 요청이다. [파일별 용도·원본·SHA-256](ASSETS.json)

## Lernen 고화질 책과 제작 원본

2026-12-02 사용자가 승인한 [고화질 책](lernen/hd/Lernen-HD.png)이 현재 정지 아트다. 완성판은 2048×3072이며, 바탕 [한지 책틀](lernen/hd/originals/Book-frame.png)은 1024×1536에서 두 배로 배치했다. 개별 소품은 [배치 기록](lernen/hd/evidence/resolution.json)에 적힌 원본 해상도와 축소율로 조립했다. 여섯 학습 칸의 이름은 독립 레터링으로 올릴 수 있다. 오른쪽 아래 03에는 공통 [0](shared/controls/digit-0.png)과 [3](shared/controls/digit-3.png)을 사용했다.

- [원본 그림 6개](lernen/hd/originals/)에는 책틀, Hören의 풍경, 맞물린 문법 조각, 뚜껑을 덮은 찻주전자, 천구의와 상점이 있다.
- [분리 소품 11개](lernen/hd/parts/) 가운데 나팔·음파·단어 묶음·낱장·한글판·ㄱ은 정지 책에 직접 들어간다. 분리된 문법 조각 두 개, 열린 찻주전자와 뚜껑, ㅏ는 후속 모션용 원화다. 애니메이션의 승인과 앱 적용은 별도 작업이다.
- 원본 전달 ZIP `Lernen-Originale.zip`의 21개 항목을 제작 폴더와 바이트 단위로 대조했다. [자산 명세](ASSETS.json)의 `lernenBook`에 ZIP의 출처와 SHA-256을, 파일별 `archiveMember`에 ZIP 내부 이름을 기록했다. 17개 원화는 최초 ImageGen PNG와 SHA-256이 일치한다. 완성판은 ZIP과 함께 제시된 별도 PNG다. [제작 당시 기록](lernen/hd/evidence/)에는 생성 프롬프트, 해상도, 원래 작업 폴더에서 사용한 조립 스크립트가 있다.

## Lernpfad 콘텐츠 보류

현재 별자리와 한지 주제 01–10은 [승인된 회전 시연에 쓰인 예시](review/fixtures/)다. 별자리를 돌리는 동작은 둘러보는 주제만 바꾼다. 실제 진도, 엽전, 완료 상태를 기록하지 않는다. 다음 제작 시점은 새 콘텐츠의 레벨별 단원 순서와 수업 ID가 확정된 뒤다. 그때 Heute의 Weiter와 Lernen 책갈피를 같은 수업에 연결한다.

## Blender와 시연 재현

[최종 .blend](globe/Lernpfad-constellations.blend)는 Blender 5.2.2 LTS에서 단독으로 열린다. 사용 이미지 5개가 파일 안에 패킹되어 있으며 외부 라이브러리 참조는 0개다. [선행 02→03 모션 연구](globe/source/Cheongu-02-03.blend)는 최종 구면을 재현하는 제작 입력이다.

재제작은 이 폴더를 복사한 뒤 복사본의 루트에서 실행한다. 두 스크립트는 상대 경로로 원본 그림 두 장을 읽는다. 세 렌더와 세 재질 맵의 재생성 결과를 보관본과 픽셀 단위로 대조했다. 오프라인 HTML은 이미지 51개를 내장한다. Python과 Pillow가 있는 제작 환경에서 다시 패키징한 HTML의 SHA-256도 승인 시연 파일과 일치했다.

```sh
blender -b --python-exit-code 1 -P globe/source/build_scene.py
blender -b --python-exit-code 1 -P globe/source/constellations.py
python review/source/package.py
```

## 통합 시연에서 확인할 수 있는 화면

| 탭 | 마지막 확인본 | 확인된 범위 |
|---|---|---|
| Spiele | 통합 시연 | 첫 장의 여덟 항목과 둘째 장의 네 모드에서 소품과 이름이 터치에 반응한다. |
| Hanok | 통합 시연 | Mein Hanok·Gye·Dancheong의 레터링 진입점, 대문과 사랑방, 퀘스트 장부를 살펴볼 수 있다. |
| Belohnungen | 통합 시연 | 고화질 자개함, Aufgaben 제목·마름모, 엽전과 풍경을 확인할 수 있다. 장부에는 일일 진행 예시 세 상태와 한옥 과제가 있다. |

## 공통 하단 네비와 Lernen 승인본

다섯 탭은 [Lernen 하단 네비 기준](shared/navigation-lernen.json)의 달력·책·주사위·대문·자개함 원본과 같은 위치를 사용한다. 선택한 곳 아래의 청록 표시만 이동한다. [최종 책](lernen/hd/Lernen-HD-registered.png)은 나팔, 한글 간격, 03 표찰 및 상점 레터링을 수정한 뒤 승인받은 판이다. 둘째 장의 소품과 터치 레터링, 보상 상자는 통합 시연에 들어 있다.
