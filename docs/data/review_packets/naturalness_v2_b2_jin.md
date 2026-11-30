# W1 B2 어휘 재검수와 Jin 표본

현재 어휘 560개 전부를 모델로 검수했다. 문구 392개를 반영하고, 표제어·레벨 직접 판단 건 47개를 원장에 기록했다.

- [항목별 원장](../naturalness_v2/W1_B2_final.csv)

## 무작위 재검수 10개

실제 레벨에서 SHA-256 시드 `hs-w1-recheck-20261130-02|<level>|<id>`의 오름차순으로 골랐다. 연결되는 문장이 있으면 정답을 확인했다.

### 출처 목록 (`vocab_b2_0622`) · 최종 문구 대조

- KO 출처 목록에는 본문에 인용한 자료를 빠짐없이 포함했다.
- DE Die Quellenliste enthielt alle im Haupttext zitierten Materialien.
- EN The list of sources included everything cited in the main text.

### 장인어른 건강 (`vocab_b2_0440`) · 최종 문구 대조

- KO 장인어른 건강이 어떠신지 여쭤보니 서먹한 분위기가 조금 풀렸어요.
- DE Als ich mich nach dem Befinden meines Schwiegervaters erkundigte, entspannte sich die Stimmung ein wenig.
- EN Asking how my father-in-law was doing eased the awkwardness a little.

### 무리해서 맞추다 (`vocab_b2_0305`) · 최종 문구 대조

- KO 모든 모임에 무리해서 맞추다 보니 정작 쉴 시간이 없어졌어요.
- DE Ich habe mir zu viel zugemutet, um bei jedem Treffen dabei zu sein. Am Ende blieb mir keine Zeit zum Ausruhen.
- EN I tried so hard to make it to every get-together that I had no time left to rest.

### 차별 (`vocab_b2_0048`) · 유지

- KO 채용 과정의 차별을 검토하려면 지원자 집단별 결과를 비교해야 한다.
- DE Um Diskriminierung im Einstellungsverfahren zu untersuchen, müssen Ergebnisse verschiedener Bewerbergruppen verglichen werden.
- EN Examining discrimination in hiring requires comparing outcomes across groups of applicants.

### 답장을 재촉하지 않다 (`vocab_b2_0308`) · 최종 문구 대조

- KO 바쁜 걸 알고 있어서 급한 일이 아니면 답장을 재촉하지 않아요.
- DE Ich weiß, dass die Person viel zu tun hat, deshalb dränge ich nur dann auf eine Antwort, wenn es dringend ist.
- EN I know they're busy, so I don't rush them for a reply unless it's urgent.

### 구비 서류 (`vocab_b1_0405`) · 최종 문구 대조

- KO 구비 서류 목록을 확인했는데 일부는 온라인으로 제출할 수 있대요.
- DE Ich habe die Liste der erforderlichen Unterlagen geprüft. Wie man mir sagte, lässt sich ein Teil davon online einreichen.
- EN I checked the list of required documents and was told that some can be submitted online.

### 위험 (`vocab_b2_0157`) · 최종 문구 대조

- KO 작업 구역을 표시하지 않으면 지나가는 사람들이 다칠 위험이 커요.
- DE Wenn der Arbeitsbereich nicht gekennzeichnet ist, besteht ein erhöhtes Verletzungsrisiko für Vorbeigehende.
- EN If the work area isn't marked off, people passing by are at greater risk of injury.

### 담당 부서 (`vocab_b2_0224`) · 유지

- KO 담당 부서에서 확인한 뒤 서면으로 답변드리겠습니다.
- DE Nach Prüfung durch die zuständige Abteilung werden wir Ihnen schriftlich antworten.
- EN After the responsible department has reviewed the matter, we will respond to you in writing.

### 무조건 (`vocab_b2_0166`) · 최종 문구 대조

- KO 비용이 낮다고 무조건 가장 싼 업체를 선택할 필요는 없어요.
- DE Nur weil ein Anbieter günstig ist, muss man sich nicht automatisch für das billigste Angebot entscheiden.
- EN There's no need to automatically choose the cheapest provider just because the price is low.

### 핵심 조건 (`vocab_b2_0576`) · 최종 문구 대조

- KO 납품 기한이 핵심 조건이라 가격과 수량은 조정할 수 있어요.
- DE Die Lieferfrist ist entscheidend. Preis und Stückzahl lassen sich noch aushandeln.
- EN The delivery deadline is the key condition. We can still negotiate the price and quantity.

## 수정분의 10% Jin 표본 (40개)

SHA-256 시드 `hs-w1-jin-20261130|<level>|<id>`로 고른 변경 항목이다. 이전 문구 및 검토 사유는 항목별 원장에서 확인할 수 있다.

- **성과** (`vocab_b2_0657`) · 학회에서 연구 성과를 발표하고 실제로 적용할 수 있는 방안을 논의했어요. / Auf der Tagung habe ich die Forschungsergebnisse vorgestellt und über Möglichkeiten ihrer praktischen Anwendung diskutiert. / I presented the research findings at a conference and discussed how they could be applied in practice.
- **여쭈다** (`vocab_b2_0200`) · 서류를 제출하기 전에 담당자께 필요한 첨부 자료가 있는지 여쭤볼게요. / Bevor ich die Unterlagen einreiche, frage ich bei der zuständigen Stelle nach, ob noch Anlagen erforderlich sind. / Before submitting the documents, I'll ask the person in charge whether I need to attach anything. / fragen / nachfragen (höfliche Form)
- **보류 사유** (`vocab_b2_0584`) · We put the discussion on hold because we didn't have enough material, and agreed on when to pick it up again.
- **술잔 올리기** (`vocab_b2_0469`) · 제사 절차를 잘 몰라서 술잔 올리기 차례가 되자 옆을 살폈어요. / Da ich den Ablauf des Ahnenrituals nicht gut kannte, schaute ich mich um, als das Darbringen des Bechers an der Reihe war. / I wasn't familiar with the steps of the ancestral rite, so I looked around when it was time to offer the cup.
- **다시 여쭤보다** (`vocab_b2_0465`) · 확실하지 않은 호칭은 틀리게 쓰기보다 다시 여쭤보는 편이 나았어요. / Wenn ich bei einer Anrede unsicher war, habe ich lieber noch einmal höflich nachgefragt, als die falsche zu verwenden. / When I wasn't sure how to address someone, it was better to ask again politely than get it wrong.
- **절망하다** (`vocab_b2_0417`) · 계획대로 되지 않더라도 지금 얻은 경험까지 사라지지는 않으니 절망하지 마. / Auch wenn nicht alles nach Plan läuft, bleibt dir die Erfahrung. Verlier also nicht den Mut. / Don't lose hope if things don't go to plan. You still have the experience you've gained.
- **간직하다** (`vocab_b2_0184`) · 할머니가 처음 보내 주신 손편지를 지금도 소중히 간직하고 있어요. / Den ersten handgeschriebenen Brief meiner Großmutter bewahre ich bis heute als Erinnerungsstück auf. / I still treasure the first handwritten letter my grandmother sent me.
- **몸매** (`vocab_b2_0152`) · 건강을 위한 운동이 몸매에 대한 부담으로 이어져서는 안 돼요. / Wer für seine Gesundheit Sport treibt, sollte sich dadurch nicht unter Druck gesetzt fühlen, eine bestimmte Figur zu haben. / Exercising for your health shouldn't turn into pressure to have a certain figure.
- **면담 기록** (`vocab_b2_0534`) · record of the discussion / meeting notes / I asked them to share the notes from the review within two days.
- **예를 갖추다** (`vocab_b2_0478`) · 절차를 잘 몰라서 어른들을 따라 예를 갖추려고 했어요. / Weil ich den Ablauf nicht gut kannte, orientierte ich mich an den Älteren, um den gebührenden Respekt zu zeigen. / I didn't know the steps well, so I followed the elders' lead to pay my respects. / den gebührenden Respekt erweisen
- **논의하다** (`vocab_b2_0022`) · 비용 분담 문제는 각 부서의 입장을 정리한 뒤 논의하죠. / Besprechen wir die Kostenaufteilung, sobald die Positionen der einzelnen Abteilungen feststehen. / Let's discuss how to share the costs once we've clarified each department's position.
- **약속 불이행** (`vocab_b2_0601`) · 약속 불이행을 입증하려고 약속 내용과 이행 기한을 표에 정리했어요. / Um zu belegen, dass die Zusage nicht eingehalten wurde, habe ich Inhalt und Frist in einer Tabelle festgehalten. / To document that the promise hadn't been kept, I put its terms and deadline in a table.
- **경력** (`vocab_b2_0053`) · 지원하신 직무와 직접 관련된 경력이 어느 정도 되세요? / Wie viel Berufserfahrung haben Sie, die für diese Stelle unmittelbar relevant ist? / How much work experience do you have that's directly relevant to this role?
- **의지하다** (`vocab_b2_0418`) · 혼자 감당하기 어려운 일이 생기면 가족에게 의지하는 것도 방법이야. / Wenn dir etwas allein zu viel wird, kannst du dir auch Rückhalt bei deiner Familie holen. / When something is too much to handle on your own, you can also lean on your family.
- **발표하다** (`vocab_b2_0063`) · 다음 주 학회에서 재택근무가 직무 만족도에 미치는 영향을 발표하기로 했어요. / Ich habe zugesagt, nächste Woche auf einer Tagung über den Einfluss von Homeoffice auf die Arbeitszufriedenheit zu sprechen. / I've agreed to present next week at a conference on how working from home affects job satisfaction.
- **이해관계** (`vocab_b2_0567`) · interests / stake / Before presenting the proposal, I disclosed my stake in the project.
- **제사상** (`vocab_b2_0467`) · Vor dem Tisch mit den Opfergaben für die Ahnen stand ich mit aneinandergestellten Füßen.
- **사생활** (`vocab_b2_0504`) · Auf die Frage zu meinem Privatleben sagte ich höflich, dass ich sie im Moment lieber nicht beantworten würde. / I politely said I'd rather not answer the question about my private life right then.
- **조절하다** (`vocab_b2_0135`) · 전기 사용량을 줄이려고 시간대에 따라 에어컨 온도를 조절해요. / Um Strom zu sparen, passe ich die Einstellung der Klimaanlage an die Tageszeit an. / I adjust the air conditioning based on the time of day to use less electricity.
- **시월드** (`vocab_b2_0436`) · Meine Freundin sprach scherzhaft von der „Schwiegerwelt“, wenn es um Schwierigkeiten mit der Familie ihres Mannes ging.
- **외출하다** (`vocab_b2_0093`) · 감염 위험이 높아서 꼭 필요한 경우에만 외출하라고 안내했어요. / Wegen der erhöhten Ansteckungsgefahr wurde empfohlen, das Haus nur in unbedingt notwendigen Fällen zu verlassen. / Because of the high risk of infection, people were advised to go out only when absolutely necessary. / das Haus verlassen
- **동사** (`vocab_b2_0123`) · 한국어에서는 동사가 문장 끝에 오는 경우가 대부분이에요. / Im Koreanischen steht das Verb in den meisten Fällen am Satzende. / In Korean, the verb usually comes at the end of the sentence.
- **수정을 책임지다** (`vocab_b2_0273`) · sich um die Korrektur kümmern / die Korrektur übernehmen
- **고지서** (`vocab_b2_0168`) · 고지서에 적힌 금액이 예상보다 커서 사용 내역을 확인했어요. / Der Betrag auf der Rechnung war höher als erwartet, deshalb habe ich die Verbrauchsdaten überprüft. / The amount on the bill was higher than expected, so I checked my usage records. / bill / payment notice / Rechnung / Zahlungsbescheid
- **뚜껑** (`vocab_b2_0139`) · 내용물이 새지 않도록 뚜껑이 제대로 닫혔는지 확인해 주세요. / Bitte prüfen Sie, ob der Deckel fest sitzt, damit nichts ausläuft. / Please make sure the lid is closed tightly so nothing leaks out.
- **주거 부담** (`vocab_b2_0625`) · 소득이 줄면 월세가 그대로여도 가계의 주거 부담은 커집니다. / Wenn das Einkommen sinkt, belasten die Wohnkosten den Haushalt stärker, selbst bei gleichbleibender Miete. / If income falls, housing costs put more strain on the household even if rent stays the same. / housing cost burden
- **해지하다** (`vocab_b2_0206`) · If you terminate the contract early, a penalty may apply.
- **분쟁 조항** (`vocab_b2_0549`) · dispute resolution clause / Klausel zur Streitbeilegung / The dispute resolution clause specifies which authority handles disputes. / Die Klausel zur Streitbeilegung nennt die zuständige Stelle.
- **강점** (`vocab_b2_0051`) · 지원하신 직무와 관련해 어떤 경험이 본인의 강점을 잘 보여 주나요? / Welche Erfahrung zeigt Ihrer Meinung nach am besten, welche Stärken Sie für diese Stelle mitbringen? / Which experience best demonstrates the strengths you'd bring to this role?
- **더불어 살아가다** (`vocab_b2_0404`) · to coexist / to live alongside one another / We have to learn to live alongside one another.
- **편견** (`vocab_b2_0405`) · 편견을 줄이려면 그 사람을 집단의 이미지로 단정하지 말아야 해. / Wer Vorurteile abbauen will, darf einen Menschen nicht anhand von Klischees über seine Gruppe beurteilen. / If you want to reduce prejudice, don't judge someone by stereotypes about their group.
- **세계** (`vocab_b2_0178`) · 같은 환경 문제라도 세계 각국의 대응 방식은 서로 달라요. / Auch auf dasselbe Umweltproblem reagieren die Länder der Welt ganz unterschiedlich. / Countries around the world respond differently even to the same environmental problem.
- **공급 부족** (`vocab_b2_0641`) · Ein knappes Angebot allein reicht nicht aus, um alle regionalen Unterschiede bei den Mieten zu erklären.
- **지구** (`vocab_a2_0221`) · 이 글은 지구의 평균 기온이 높아지는 원인을 여러 관점에서 설명한다. / Der Text erklärt aus verschiedenen Blickwinkeln, warum die Durchschnittstemperatur der Erde steigt. / The article looks at the reasons for the rise in Earth's average temperature from several perspectives.
- **비교 기준** (`vocab_b2_0554`) · 자료마다 비교 기준이 다르면 수치만으로는 우열을 가리기 어려워요. / Wenn die Daten nach unterschiedlichen Maßstäben erhoben wurden, lässt sich allein an den Zahlen kaum erkennen, was besser abschneidet. / If the sources use different criteria, the numbers alone won't tell you which comes out ahead.
- **한쪽에만** (`vocab_b2_0442`) · 명절마다 한쪽에만 가면 다른 쪽 가족이 서운해할 수 있어요. / Wenn wir an Feiertagen immer nur eine Familie besuchen, kann sich die andere übergangen fühlen. / If we visit only one side of the family every holiday, the other side may feel left out. / nur auf einer Seite / nur bei einer Familie / only one side / one side only
- **오늘은 여기까지** (`vocab_b2_0513`) · let's stop here for today / I said, 'Let's stop here for today,' and we agreed to talk about the rest later. / Ich sagte: „Lassen wir es für heute dabei“, und wir vereinbarten, den Rest später zu besprechen.
- **되돌아보다** (`vocab_b2_0240`) · 그 선택이 남긴 영향을 되돌아보며 다음 결정에서 무엇을 우선할지 정했어요. / Im Rückblick auf die Folgen dieser Wahl habe ich beschlossen, was bei der nächsten Entscheidung Vorrang haben soll. / Looking back on the effects of that choice, I decided what to prioritize in my next decision.
- **본질적이다** (`vocab_b2_0068`) · to be fundamental / to be essential
- **자음** (`vocab_b2_0126`) · 한글은 기본 자음 열네 개와 된소리 자음 다섯 개를 사용해요. / Hangul verwendet vierzehn Grundkonsonantenzeichen und fünf Zeichen für gespannte Konsonanten. / Hangul uses fourteen basic consonant letters and five letters for tense consonants.

## 학습 키 또는 레벨 판단 대기

- `vocab_b2_0401` 제 멋대로 · FLAG_LEXEME
- `vocab_b2_0267` 의견을 좁히다 · FLAG_LEXEME
- `vocab_b2_0297` 서로 한발씩 양보하다 · FLAG_LEXEME
- `vocab_a2_0283` 세뱃돈 사양 · FLAG_LEXEME
- `vocab_b2_0438` 명절 순환 · FLAG_LEXEME
- `vocab_b2_0460` 관계 말 · FLAG_LEXEME
- `vocab_b2_0462` 호칭 질문 · FLAG_LEXEME
- `vocab_b2_0464` 호칭 메모 · FLAG_LEXEME
- `vocab_b2_0466` 호칭을 미루다 · FLAG_LEXEME
- `vocab_b2_0479` 용돈 드리다 · FLAG_LEXEME
- `vocab_b2_0480` 더치페이 오해 · FLAG_LEXEME
- `vocab_b2_0487` 돈 농담 · FLAG_LEXEME
- `vocab_b2_0491` 전 부침 · FLAG_LEXEME
- `vocab_b2_0492` 설거지 교대 · FLAG_LEXEME
- `vocab_b2_0496` 휴식 교대 · FLAG_LEXEME
- `vocab_b2_0506` 거절 문장 · FLAG_LEXEME
- `vocab_b2_0509` 가족 기대 · FLAG_LEXEME
- `vocab_b2_0511` 반복 요구 · FLAG_LEXEME
- `vocab_b2_0518` 호칭 공개 · FLAG_LEXEME
- `vocab_b2_0519` 모임 지각 · FLAG_LEXEME
- `vocab_b2_0520` 단체 인사 · FLAG_LEXEME
- `vocab_b2_0521` 자리 양보 · FLAG_LEXEME
- `vocab_b2_0523` 커플 호칭 · FLAG_LEXEME
- `vocab_b2_0526` 밖에서 예의를 · FLAG_LEXEME
- `vocab_b2_0531` 역량 기술 · FLAG_LEXEME
- `vocab_b2_0535` 강점 서술 · FLAG_LEXEME
- `vocab_b2_0551` 원문 대조 · FLAG_LEXEME
- `vocab_b2_0561` 출처 계층 · FLAG_LEXEME
- `vocab_b2_0562` 공유 보류 · FLAG_LEXEME
- `vocab_b2_0566` 회의 기록문 · FLAG_LEXEME
- `vocab_b2_0577` 대안 제시 · FLAG_LEXEME
- `vocab_b2_0578` 침묵 구간 · FLAG_LEXEME
- `vocab_b2_0582` 이해 확인 · FLAG_LEXEME
- `vocab_b2_0586` 합의 문장 · FLAG_LEXEME
- `vocab_b2_0589` 가정 명시 · FLAG_LEXEME
- `vocab_b2_0590` 영향 집단 · FLAG_LEXEME
- `vocab_b2_0592` 반대 시나리오 · FLAG_LEXEME
- `vocab_b2_0594` 권고 문장 · FLAG_LEXEME
- `vocab_b2_0603` 재발 기록 · FLAG_LEXEME
- `vocab_b2_0604` 감정 분리 · FLAG_LEXEME
- `vocab_b2_0605` 우회 채널 · FLAG_LEXEME
- `vocab_b2_0613` 한계 문장 · FLAG_LEXEME
- `vocab_b2_0614` 교차 확인 · FLAG_LEXEME
- `vocab_b2_0617` 결과의 강도 · FLAG_LEXEME
- `vocab_b2_0618` 도표 읽기 · FLAG_LEXEME
- `vocab_b2_0619` 반례 찾기 · FLAG_LEXEME
- `vocab_b2_0627` 사람의 재검토 · FLAG_LEXEME
