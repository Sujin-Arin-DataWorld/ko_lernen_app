# 한글소리 다섯 탭 레터링

[두 시연 파일 복원](../README.md) 후 Schriftprobe.html을 열면 왼쪽에서 승인 원본을, 오른쪽에서 직접 입력한 문구를 같은 글자 크기로 비교할 수 있습니다. ‘원본 문구를 낱글자로 비교’를 누르면 오른쪽만 글꼴로 다시 조판합니다. 원본과 새 조판의 차이는 이 상태에서 확인할 수 있습니다.

## 승인 원본과 새 글자

같은 탭·같은 용도에 등록된 문구를 입력하면 해당 PNG 원본을 표시합니다. 원본 저장은 SHA-256이 같은 파일을 돌려줍니다. 게임 이름과 보상 퀘스트에 있는 Wortkette는 각각 다른 원본입니다. 같은 탭·용도의 승인 단어만 이어 붙인 문구는 기존 단어 단위로 조합합니다.

새 문구는 아래 OpenType 컬러 글꼴로 조판합니다. 글꼴에는 승인 이미지에서 측정한 윤곽, 자폭, 커닝과 재질을 담았습니다. 원본에 없는 글자는 같은 계열의 실측 글자 또는 별도 라이선스의 골격을 사용해 설계했습니다. 새 문구는 승인 후보입니다. 사용자가 승인한 독립 PNG는 원문과 함께 추가 등록할 수 있습니다.

| 쓰임 | 설치할 글꼴 |
| --- | --- |
| Heute 제목, 수업명 | HeuteTitel, HeuteLektion |
| Lernen 제목, 콘텐츠, 별지도, 자수 단원 번호 | LernenTitel, LernenInhalt, Lernpfad, Lektionszahl |
| Spiele 콘텐츠, 오늘의 게임 | SpieleInhalt, Tageschallenge |
| 한옥 상위 탭, 행동 문구 | HanokRegister, HanokAktion |
| 보상 제목, Aufgaben 소제목, 퀘스트 이름, 금박 숫자 | BelohnungenTitel, AufgabenKopf, BelohnungenAufgabe, Gold |
| 레벨 레터링 | Stufe |

reference-fonts의 TTF는 독일어 대·소문자, 움라우트, ß, 숫자와 구두점을 포함한 편집 가능 컬러 글꼴입니다. index.json에는 각 글자의 자료 출처와 탭별 연결이 있습니다. 독일어 폰트가 다루지 않는 한글은 웹 견본에서 기존 한글 보조 글꼴로 표시합니다. 개별 손글씨·캐릭터 장식은 해당 원본 PNG로 보존합니다.

[설치용 ZIP](HangulSori-5Tab-Typefaces.zip)에는 Edition 글꼴 15종과 재배포 라이선스가 있습니다. 각 글꼴은 새 단어를 낱글자로 조판하고, 같은 용도의 등록 문구를 입력하면 승인된 워드마크를 표시합니다. 예를 들어 SpieleInhalt에서 Wortkette는 게임 원본으로, Wortketten은 낱글자로 표시합니다. SVG 표에는 원본 PNG 전체를 담았고 비트맵 렌더러용 sbix 스트라이크도 제공합니다. 편집기의 컬러 글꼴·합자 지원에 따라 표시 해상도와 방식이 달라질 수 있습니다. Edition에서 합자를 직접 선택할 때는 words.json의 codepoint를 씁니다. 등록된 문구를 원본 해상도로 내보내려면 견본에서 ‘원본 PNG 저장’을 선택합니다.

## 웹 연결

system.css, reference-fonts/faces.js, system.js 순으로 로드합니다. masters.json의 각 항목에 대해 register(tab,kind,label,source,bounds,size)를 호출합니다. source에 원본 PNG 데이터 URL을 넣으면 원본 바이트를 그대로 내보냅니다. 문구는 화면 읽기용 문자열과 동일하게 유지됩니다.

    <sori-lettering tab="Belohnungen" kind="quest" label="Neue Wörter sammeln"></sori-lettering>

    await HangulSoriLettering.png('Belohnungen','quest','Neue Wörter sammeln');
    await HangulSoriLettering.png('Spiele','content','Wortkette',{typeset:true});

typeset 옵션은 원본과 동일 문구를 낱글자로 다시 조판해 대조할 때 사용합니다. 웹 뷰는 원본문구를 우선합니다. reference-fonts의 TTF는 견본에서 낱글자 자체를 검증하는 데 쓰입니다. 이전 판의 워드마크 전용 다섯 글꼴은 build_wordmark_fonts.py로 다시 만들 수 있습니다.

## 제작 자료

reference_measure.py에서 원본별 글자 윤곽과 기준선을 측정합니다. build_reference_faces.py는 각 역할의 자형을 벡터화하고 측정된 색층과 자간을 OpenType에 기록합니다. 사용된 보충 자형의 라이선스가 글꼴과 함께 제공됩니다. build_preview.py는 등록 PNG의 SHA-256을 확인하고 오프라인 견본을 만듭니다. check.cjs는 견본에서 실제 입력·PNG 저장·작은 화면·원본 해시를 검증합니다.

새로 제작할 때는 build_reference_faces.py, build_installable.py, build_preview.py 순서로 실행합니다. check_shaping.py는 HarfBuzz로 단어 경계를 검사하고 check_installable.cjs는 브라우저에서 설치용 파일의 컬러 렌더링을 확인합니다. check_geometry.cjs가 남기는 comparison.json은 일곱 문구를 낱글자로 재조판했을 때의 비율과 윤곽 차이를 기록합니다. 이 수치는 새로운 문구의 일치율을 의미하지 않습니다.

2026년 12월 2일 공식 규격을 확인했습니다. 색면과 입체 가장자리를 서로 다른 벡터 층에 담고, 견본은 입력 문자열과 접근 가능한 이름을 유지하도록 구성했습니다. [Microsoft OpenType COLR](https://learn.microsoft.com/en-us/typography/opentype/spec/colr) · [Apple Typography](https://developer.apple.com/design/human-interface-guidelines/typography)


## 검수 실행

저장소의 Playwright 의존성과 Chrome을 설치한 환경에서 이 폴더를 기준으로 실행합니다. 낱글자 검사의 Python 의존성은 Pillow, fonttools, uharfbuzz입니다. 새 자형을 제작할 때는 NumPy, OpenCV, SciPy, contourpy도 사용합니다.

~~~sh
python build_preview.py
python -m zipfile -e HangulSori-5Tab-Typefaces.zip installable-fonts
python build_wordmark_fonts.py
python check_shaping.py
node check_installable.cjs
node check.cjs
~~~