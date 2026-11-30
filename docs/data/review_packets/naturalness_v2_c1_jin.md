# W1 C1 어휘 재검수와 Jin 표본

현재 어휘 288개 전부를 모델로 검수했다. 문구 148개를 반영하고, 표제어·레벨 직접 판단 건 15개를 원장에 기록했다.

- [항목별 원장](../naturalness_v2/W1_C1_final.csv)

## 무작위 재검수 10개

실제 레벨에서 SHA-256 시드 `hs-w1-recheck-20261130-02|<level>|<id>`의 오름차순으로 골랐다. 연결되는 문장이 있으면 정답을 확인했다.

### 실적 (`vocab_c1_0268`) · 최종 문구 대조

- KO 지난해 실적이 시장 전망을 웃돌자 발표 직후 회사의 주가가 크게 올랐다.
- DE Da das Ergebnis des vergangenen Jahres die Markterwartungen übertraf, stieg der Aktienkurs unmittelbar nach der Bekanntgabe deutlich.
- EN The company's share price jumped after it reported that last year's results beat market expectations.

### 자리를 재협상하다 (`vocab_c1_0060`) · 최종 문구 대조

- KO 소설의 주인공은 가족 안에서 자신의 자리를 재협상하다가 오랫동안 미뤄 온 갈등과 마주한다.
- DE Als die Hauptfigur ihre Stellung in der Familie neu aushandelt, muss sie sich einem lange aufgeschobenen Konflikt stellen.
- EN As the protagonist renegotiates their place in the family, they face a conflict that has long been put off.

### 위험 등급 (`vocab_c1_0086`) · 유지

- KO 기관은 위험 등급을 높인 이유와 판단 기준을 함께 공개했다.
- DE Die Behörde veröffentlichte sowohl die Gründe für die höhere Risikostufe als auch die Entscheidungskriterien.
- EN The agency published both the reasons for raising the risk level and the criteria used.

### 여론 (`vocab_c1_0241`) · 최종 문구 대조

- KO 정치인들은 개편안에 대한 여론의 변화를 살피며 공개 토론에서 발언 수위를 낮췄다.
- DE Die Politiker verfolgten, wie sich die öffentliche Meinung zur geplanten Reform entwickelte, und mäßigten in der öffentlichen Debatte den Ton.
- EN Politicians monitored shifts in public opinion on the proposed reform and toned down their remarks in the public debate.

### 제도 접근성 (`vocab_c1_0224`) · 유지

- KO 신청 자격이 있어도 안내가 복잡하면 제도 접근성이 낮습니다.
- DE Auch wenn man antragsberechtigt ist, erschweren komplizierte Hinweise den Zugang zum System.
- EN Even if you are eligible to apply, complicated guidance makes the program hard to access.

### 참여 피로 (`vocab_c1_0142`) · 최종 문구 대조

- KO 잦은 회의로 생기는 참여 피로를 줄이기 위해 일정과 논의할 안건을 조정했다.
- DE Um der Beteiligungsmüdigkeit durch häufige Sitzungen entgegenzuwirken, wurden Termine und Tagesordnungspunkte angepasst.
- EN The schedule and agenda were adjusted to reduce participation fatigue from frequent meetings.

### 불편을 감수하다 (`vocab_c1_0007`) · 최종 문구 대조

- KO 이용자가 매번 불편을 감수하게 두는 대신 운영 절차 자체를 바꿔야 합니다.
- DE Statt den Nutzern jedes Mal Unannehmlichkeiten zuzumuten, müssen wir den Ablauf selbst ändern.
- EN Instead of leaving users to put up with inconvenience every time, we need to change the process itself.

### 지역 여건 (`vocab_c1_0145`) · 유지

- KO 전국 평균만을 기준으로 계획하면 교통과 인구 구성 같은 지역 여건을 놓칠 수 있다.
- DE Wer ausschließlich mit dem Landesdurchschnitt plant, übersieht möglicherweise lokale Bedingungen wie Verkehr und Bevölkerungsstruktur.
- EN Planning solely around national averages may overlook local conditions such as transport and demographics.

### 선택의 폭을 넓히다 (`vocab_c1_0042`) · 최종 문구 대조

- KO 대중교통의 배차 간격을 줄이면 자가용 없이 이동할 수 있는 선택의 폭이 넓어져요.
- DE Wenn Busse und Bahnen öfter fahren, gibt es mehr Möglichkeiten, ohne Auto unterwegs zu sein.
- EN When public transit runs more often, people have more ways to get around without a car.

### 보여 주기식 대책에 그치다 (`vocab_c1_0047`) · 최종 문구 대조

- KO 사진 촬영 뒤에 관리가 멈춘다면 보여 주기식 대책에 그칠 가능성이 커요.
- DE Wenn die Pflege nach dem Fototermin endet, bleibt die Maßnahme wahrscheinlich reine Symbolik.
- EN If maintenance stops after the photo op, the measure will probably turn out to be little more than a token gesture.

## 수정분의 10% Jin 표본 (15개)

SHA-256 시드 `hs-w1-jin-20261130|<level>|<id>`로 고른 변경 항목이다. 이전 문구 및 검토 사유는 항목별 원장에서 확인할 수 있다.

- **실무** (`vocab_c1_0267`) · Dank langjähriger Praxiserfahrung genießt Andrea das Vertrauen im Team. / Thanks to years of hands-on experience, Andrea has earned the team's trust.
- **수치를 부풀리다** (`vocab_c1_0019`) · 그래프의 세로축 범위를 임의로 조정하면 수치를 부풀려 보이게 할 수 있습니다. / Wer die Grenzen der senkrechten Achse willkürlich verschiebt, kann die Veränderung im Diagramm größer erscheinen lassen, als sie tatsächlich ist. / Arbitrarily changing the range of the vertical axis can make the change look larger than it actually is.
- **경계** (`vocab_c1_0216`) · 공동 작업 전에 연락 가능 시간 등 서로의 경계를 확인하면 갈등을 줄일 수 있다. / Konflikte lassen sich eher vermeiden, wenn vor der Zusammenarbeit persönliche Grenzen besprochen werden, etwa wann man erreichbar ist. / Discussing personal boundaries before working together, including when people are available, can help prevent conflict.
- **보완책** (`vocab_c1_0222`) · Ohne ergänzende Maßnahmen zur Fehlerverringerung darf nicht allein die Geschwindigkeit der automatisierten Vorauswahl hervorgehoben werden.
- **인용** (`vocab_c1_0180`) · 보고서에서 전문가의 발언을 인용할 때는 출처와 발언 당시의 맥락을 함께 밝혀야 합니다. / Wer in einem Bericht eine Fachperson zitiert, muss die Quelle und den Kontext der Äußerung angeben. / When quoting an expert in a report, we need to give both the source and the context of the remark.
- **착취** (`vocab_c1_0198`) · 이 글은 자발적 참여를 내세워 무급 노동을 계속 요구하면 착취로 이어질 수 있다고 지적한다. / Der Text weist darauf hin, dass es zu Ausbeutung führen kann, wenn unter Verweis auf freiwillige Teilnahme immer wieder unbezahlte Arbeit verlangt wird.
- **무보수** (`vocab_c1_0193`) · ohne Vergütung / without pay
- **이론적** (`vocab_c1_0277`) · This paper covers both the theoretical background and real-world examples.
- **과부하** (`vocab_c1_0199`) · 행사 직전 문의가 폭주하면서 소수 운영진에게 업무가 몰려 과부하가 걸렸다. / Kurz vor der Veranstaltung gingen so viele Anfragen ein, dass einige wenige im Organisationsteam überlastet waren. / Just before the event, a flood of inquiries overwhelmed a handful of organizers.
- **접근 가능한 장소** (`vocab_c1_0139`) · barrierefreier Veranstaltungsort / Wenn ein barrierefreier Veranstaltungsort schwer zu finden ist, muss geprüft werden, ob zusätzlich eine Online-Teilnahme möglich ist. / If an accessible venue is difficult to secure, organizers need to consider offering online participation as well.
- **생활 동선을 고려하다** (`vocab_c1_0039`) · Sammelbehälter sollten dort stehen, wo die Menschen tatsächlich vorbeikommen. Ausschlaggebend ist der Weg, den sie nehmen, auch wenn ein anderer Standort schöner aussieht.
- **주장의 강도** (`vocab_c1_0078`) · 설문 결과를 인과관계의 근거로 제시할 때는 자료가 뒷받침하는 수준에 맞춰 주장의 강도를 조절해요. / Wer Umfrageergebnisse als Belege für einen Kausalzusammenhang anführt, muss die Aussage darauf abstimmen, was die Daten tatsächlich stützen. / When citing survey results as evidence of a causal relationship, adjust the strength of the claim to what the data actually support.
- **점검 로그** (`vocab_c1_0160`) · Ein Prüfprotokoll muss neben dem Prüfdatum auch festgestellte Probleme und Folgemaßnahmen enthalten. / An inspection log must record the inspection date, any problems found, and the action taken to follow up.
- **속보 자제** (`vocab_c1_0090`) · 사실관계가 확인될 때까지는 속보 자제 원칙을 지키고 다음 확인 시각을 안내해야 합니다. / Solange die Fakten noch nicht bestätigt sind, müssen wir mit Eilmeldungen zurückhaltend sein und angeben, wann wir die Angaben erneut prüfen. / Until the facts are verified, we need to hold off on breaking news and say when we will check again.
- **정착 역량** (`vocab_c1_0223`) · 지역 정착 역량을 평가하려면 일자리뿐 아니라 주거와 교육 여건까지 함께 살펴야 합니다. / local capacity to support settlement / Um die Aufnahmekapazität einer Region einzuschätzen, müssen neben Arbeitsplätzen auch die Wohn- und Bildungsmöglichkeiten betrachtet werden. / Assessing a region's capacity to support settlement means looking at housing and education as well as jobs.

## 학습 키 또는 레벨 판단 대기

- `vocab_c1_0032` 잘못된 안심을 주다 · FLAG_LEXEME
- `vocab_c1_0035` 상황을 계속 갱신하다 · FLAG_LEXEME
- `vocab_c1_0069` 침묵의 동의 · FLAG_LEXEME
- `vocab_c1_0071` 노동을 보이게 하다 · FLAG_LEXEME
- `vocab_c1_0072` 공평을 설계하다 · FLAG_LEXEME
- `vocab_c1_0087` 비전문가 설명 · FLAG_LEXEME
- `vocab_c1_0097` 문항 유도 · FLAG_LEXEME
- `vocab_c1_0116` 행동 문턱 · FLAG_LEXEME
- `vocab_c1_0127` 대기 불이익 · FLAG_LEXEME
- `vocab_c1_0134` 발언 할당 · FLAG_LEXEME
- `vocab_c1_0162` 교육 갱신 · FLAG_LEXEME
- `vocab_c1_0168` 지속 점검표 · FLAG_LEXEME
- `vocab_c1_0169` 표본 · RELEVEL
- `vocab_c1_0178` 검증 · RELEVEL
- `vocab_c1_0191` 권고 · RELEVEL
