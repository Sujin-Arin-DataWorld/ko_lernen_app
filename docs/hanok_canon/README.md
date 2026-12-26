# 일두고택 Blender 디자인 정본

2026-12-25 사용자의 명시적 요청으로 승격했다. 11동과 대문·협문·담장·마당·식재의 외형과 재질은 이 정본을 기준으로 삼는다. 정확한 파일과 해시는 [정본 등록](CANONICAL_PROMOTION.json)에 있다.

[갤러리](review/index.html): 고택 장면 12장, 건물 15장, 사랑채 360° 8장, 내부 5장, 건설 16스텝. 이미지는 원본 PNG와 픽셀이 같은 무손실 WebP다.

**앱 화면에서는 [폐허와 복원 장면 정본](ruin/README.md)을 따른다.** 솟을대문 다음에 사랑채를 짓고, 나머지 건물은 지을 때까지 빈터다. 위 갤러리의 사랑채 16스텝은 완성된 고택을 배경으로 둔 외형 참고용이며 단계 화면으로 쓰지 않는다.

## R16과의 관계

- 외형·재질 기준: 이 정본이 R16을 대신한다.
- 앱 실행: **아직 R16이다.** 이 등록은 앱 이미지, 128공정, 학습 ID, 진도, 보상을 바꾸지 않는다.
- R16 원본과 계약은 그대로 보존한다.

앱에 연결하려면 나머지 건물의 공정별 렌더와 투명 배경 이미지가 더 필요하다. 이번에 공정 렌더가 있는 건물은 사랑채(16스텝)뿐이다.

## 원본 복원

.blend 두 개(고택 전체 약 1GB, 사랑채 약 211MB)는 GitHub 파일 한도를 넘어 비공개 보관소에 조각으로 두었다. [ARCHIVE.json](ARCHIVE.json)의 고정 커밋을 새 저장소로 받은 뒤, main 루트에서 새 폴더로 복원한다.

```powershell
git init C:/dev/ildu-canon-restore
git -C C:/dev/ildu-canon-restore remote add origin https://github.com/Sujin-Arin-DataWorld/hangulsori-archive.git
git -C C:/dev/ildu-canon-restore fetch --depth=1 origin 49c14b451364295bd2925def8c7c59c05033bcef
python -X utf8 tool/hanok_scene/restore_ildu_r16.py C:/dev/ildu-canon-restore 49c14b451364295bd2925def8c7c59c05033bcef canon-native C:/dev/ildu-canon-native
```

- `canon-native`: `estate.blend`(카메라 9개), `sarangchae.blend`. 텍스처 내장, 외부 라이브러리 없음, Blender 5.2.
- `canon-gallery`: 렌더 원본 PNG와 갤러리.
- `canon-tools`: 제작 스크립트와 텍스처. 처음부터 다시 조립하려면 기존 고택 .blend 입력이 따로 필요하며 이 보관본에는 없다. 편집은 `canon-native`에서 시작한다.
- `canon-inputs`: 식재현황도와 수종표.

로컬 편집본: `C:/dev/hangulsori/_codex_artifacts/ildu-canon-estate-20261225`

## 정한 것과 한계

- 계절은 가을이다. 도면의 129그루 중 125그루를 심었고, 벽이나 건물에 걸리는 나무는 가까운 빈자리로 옮겼다.
- 대문 글귀는 사진에서 읽은 一蠹宗宅·忠孝傳家를 쓴다.
- 초가 마을, 빨래, 가마 같은 생활 소품은 연출이며 고증 자료가 아니다.
- 한지 벽지는 사랑채 방에만 적용했다.
