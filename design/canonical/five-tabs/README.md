# 한글소리 5탭 디자인 정본

2026-12-02 사용자 승인 범위. 이 폴더의 정본은 화면 구성, 개별 디자인 에셋과 천구의 조작이다. 레벨별 주제와 실제 수업 연결은 Claude와 작업 중인 새 콘텐츠가 완료된 뒤 정한다. 이 패키지는 앱 번들 밖에 보관한다.

| 승인 대상 | 열어볼 파일 | 사용 기준 |
|---|---|---|
| Heute 대표 UI | [Heute](screens/Heute.png) | 시장 장면, 한지 단원 카드, 원본 금색 Weiter, Bisher gelernt의 위치와 위계. 화면의 03과 수업명은 당시 예시다. |
| Lernen 대표 UI | [Lernen](screens/Lernen.png) · [책 원본](lernen/Book.png) | 첫 장의 여섯 콘텐츠, 아래 왼쪽 Lernpfad와 오른쪽 이어갈 단원. 사용자 승인 첨부와 당시 비교판의 RGB 픽셀이 일치한다. |
| 수준과 번호 | [A1–C2 및 .1·.2](shared/levels/) · [숫자·책갈피](shared/controls/) · [승인 당시 01·02가 들어간 한지](review/fixtures/numbered-folios/) | 숫자·레터링의 외형을 보존한다. 단원 번호와 학습 기록 사이의 연결은 새 교육과정에 따른다. |
| 천구의 외형과 회전 | [최종 Blender 파일](globe/Lernpfad-constellations.blend) · [직접 굴려보기](review/Lernen-Lernpfad.html) · [기록 영상](review/Lernpfad-01-04.mp4) | Lernen 책 왼쪽 아래에서 연다. 별자리가 구 표면에 붙고, 수직·수평·사선 회전, 멈춤과 역방향 탐색에 따라 아래 한지가 바뀐다. |
| 한옥 V6 | [Mein Hanok](screens/Hanok.png) · [Gye](screens/Gye.png) · [Dancheong](screens/Dancheong.png) | 세 하위 탭을 함께 제시한 뒤 받은 “한옥탭은 통과”를 적용한다. Gye는 미가입 첫 방문 화면이다. 이 승인은 세 화면의 시각 구성에 해당한다. |

## 원본과 승인 근거

- Heute의 [제목 없는 전체 판](heute/approved-composition-base.png)과 [독립 Heute 레터링](heute/Heute-lettering.png)을 함께 보관한다. 시장 가판대와 Bisher gelernt는 판에 포함되어 있다.
- Lernen의 [콘텐츠 레터링](lernen/lettering/)은 독립 PNG이며, 여섯 콘텐츠 그림은 승인된 책에 인쇄되어 있다. [둘째 장](lernen/reference/second-page.png)은 이후 삭제를 요청한 Alle Stufen과 Zur Lektion이 남아 있는 배치 참고본이다.
- [공통 에셋](shared/)에는 사용자가 지정한 배경, 구름, 설정, 엽전, 달력, 네 아이콘이 담긴 원본 내비게이션 시트, 두 Weiter 원본, 승인된 Themenblatt가 들어 있다. 캡처에서 에셋을 잘라내지 않는다.
- 한옥의 [장면 원본](hanok/plates/)과 [하위 탭 레터링](hanok/lettering/)은 각각 ImageGen PNG다. V6 완성 화면은 당시 레이어와 화면 배치를 444×888, 배율 2로 다시 캡처했다. 세 PNG 모두 당시 기록과 파일 크기가 일치했다. Mein Hanok과 Gye는 당시 리뷰 JPEG와 대조한 영역의 RGB 오차가 0이었다. Dancheong은 당시 레이어와 파일 크기를 확인했다. [원래 리뷰 보드](hanok/evidence/v6-Lernen-Gye-Belohnungen-Hanok-review.jpg) · [검수 수치](hanok/evidence/recovery.json)
- 승인 근거는 2026-12-01 대화의 “heute 탭은 승인할게”, “lernen 대표 탭 ui 승인”, “2,1이런 숫자 에셋도 너무좋고, 승인”, “한옥탭은 통과”와 2026-12-02의 천구의·에셋 정본 승격 요청이다. [파일별 용도·원본·SHA-256](ASSETS.json)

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

## 나머지 탭 검토 현황

| 탭 | 마지막 확인본 | 확인된 범위 |
|---|---|---|
| Spiele | V6 | A1 선택기와 8개 게임을 담은 대표 화면까지 제작. 특정 게임을 골라 주제나 라운드로 들어가는 동작은 이 화면의 승인 범위 밖이다. 전체 화면 승인 대기. |
| Belohnungen | V8 | 큰 자개함·가구, Aufgaben 레터링, 마름모 1/3, 지급된 +20·예정 +10·풍경과 보자기 보상의 세 행까지 제작. 지급 수치는 목업 예시다. 전체 화면 승인 대기. |
