# W1 C2 어휘 재검수와 Jin 표본

현재 어휘 264개 전부를 모델로 검수했다. 문구 158개를 반영하고, 표제어·레벨 직접 판단 건 14개를 원장에 기록했다.

- [항목별 원장](../naturalness_v2/W1_C2_final.csv)

## 무작위 재검수 10개

실제 레벨에서 SHA-256 시드 `hs-w1-recheck-20261130-02|<level>|<id>`의 오름차순으로 골랐다. 연결되는 문장이 있으면 정답을 확인했다.

### 호칭 관습 (`vocab_c2_0242`) · 최종 문구 대조

- KO 기사는 직함 대신 이름으로 직원을 부르는 회사에서 호칭 관습과 실제 의사결정 구조가 일치하는지 살핀다.
- DE Der Artikel untersucht, ob in einem Unternehmen, das Beschäftigte mit Namen statt mit Titeln anspricht, dieser Umgang auch der tatsächlichen Entscheidungsstruktur entspricht.
- EN The article examines whether a company that addresses employees by name instead of by title is equally nonhierarchical in how it makes decisions.

### 대표성 (`vocab_c2_0224`) · 최종 문구 대조

- KO 한 단체가 이주민 전체를 대변한다고 보기 전에 누구의 의견이 반영됐는지 따져 대표성을 평가해야 합니다.
- DE Bevor man annimmt, dass ein Verband für alle Zugewanderten spricht, muss geprüft werden, wessen Ansichten er tatsächlich vertritt.
- EN Before assuming an association speaks for all migrants, we need to assess whose views it actually represents.

### 복수 서사 (`vocab_c2_0106`) · 유지

- KO 복수 서사를 나란히 두면 승자의 관점만으로 사건을 설명하기 어려워져요.
- DE Wenn mehrere Erzählungen nebeneinanderstehen, lässt sich das Ereignis schwerer allein aus Sicht der Sieger erklären.
- EN Putting multiple narratives side by side makes it harder to explain the event solely from the winners' perspective.

### 피해 구제 (`vocab_c2_0163`) · 최종 문구 대조

- KO 피해 구제가 적절했는지는 보상액뿐 아니라 잘못된 결정이 수정되었는지도 함께 살펴 판단해야 한다.
- DE Um zu beurteilen, ob die Abhilfe angemessen war, muss man sowohl die Höhe der Entschädigung als auch die Frage berücksichtigen, ob die fehlerhaften Entscheidungen korrigiert wurden.
- EN Assessing whether the redress was adequate requires weighing both the amount of compensation and whether the incorrect decisions were corrected.

### 이름을 되찾다 (`vocab_c2_0070`) · 최종 문구 대조

- KO 별명으로만 불리던 인물이 이름을 되찾으면서 독자도 그 인물의 삶을 새롭게 보게 된다.
- DE Als die Figur, die bisher nur beim Spitznamen genannt wurde, ihren Namen zurückgewinnt, erscheint ihr Leben auch für die Leserschaft in einem neuen Licht.
- EN As a character previously known only by a nickname reclaims their name, readers also begin to see their life differently.

### 책임을 시스템 탓으로 돌리다 (`vocab_c2_0044`) · 판단 대기

- KO 자동으로 나온 결과라는 말만으로 책임을 시스템 탓으로 돌릴 수는 없어요.
- DE Die Aussage, das Ergebnis sei automatisch entstanden, reicht nicht aus, um die Verantwortung auf das System zu schieben.
- EN Saying the result was automated is not enough to shift responsibility onto the system.

### 담론 프레임 (`vocab_c2_0217`) · 최종 문구 대조

- KO 집값 문제를 개인의 선택으로만 제시하는 담론 프레임은 제도 조건을 가립니다.
- DE Ein Diskursrahmen, der Wohnimmobilienpreise allein als Frage persönlicher Entscheidungen darstellt, blendet institutionelle Rahmenbedingungen aus.
- EN Framing the problem of housing prices solely as a matter of personal choice obscures institutional conditions.

### 각색 (`vocab_c2_0194`) · 유지

- KO 영화 각색 과정에서 원작의 사건 순서와 인물의 동기가 달라졌다.
- DE Bei der Verfilmung wurden die Reihenfolge der Ereignisse und die Motive der Figuren gegenüber der Vorlage verändert.
- EN The film adaptation changed the order of events and the characters' motivations from the original work.

### 시점을 교차하다 (`vocab_c2_0015`) · 판단 대기

- KO 같은 하루를 세 인물의 시점으로 교차해 보여 주니 서로의 오해가 선명해집니다.
- DE Derselbe Tag wird abwechselnd aus der Sicht dreier Figuren erzählt. Dadurch werden ihre Missverständnisse deutlich.
- EN Showing the same day through three alternating perspectives makes their misunderstandings clear.

### 미화 (`vocab_c2_0195`) · 최종 문구 대조

- KO 회고록의 미화는 과거 관계의 갈등과 책임을 흐릴 수 있다.
- DE Beschönigungen in Memoiren können Konflikte und Verantwortung in vergangenen Beziehungen verdecken.
- EN Idealizing the past in a memoir can obscure conflict and responsibility in earlier relationships.

## 수정분의 10% Jin 표본 (16개)

SHA-256 시드 `hs-w1-jin-20261130|<level>|<id>`로 고른 변경 항목이다. 이전 문구 및 검토 사유는 항목별 원장에서 확인할 수 있다.

- **용례** (`vocab_c2_0243`) · Ein Vergleich der Verwendungsbeispiele zeigt, in welchen unterschiedlichen Situationen dieselbe koreanische Honorifikform gebraucht wird.
- **담당자 재심사** (`vocab_c2_0123`) · 자동 판정 후 담당자 재심사가 기존 점수를 다시 확인하는 데 그친다면 이의 제기는 형식에 불과하다. / reassessment by a staff member / Wenn die erneute Prüfung durch eine zuständige Person lediglich den automatisch vergebenen Punktwert bestätigt, bleibt der Einspruch eine Formsache. / If the staff member reviewing an automated decision merely confirms the original score, the appeal is a formality.
- **발화를 맥락에서 떼어 내다** (`vocab_c2_0032`) · If a single sentence is taken out of context, it can be read as meaning the opposite of what was intended.
- **화자** (`vocab_c2_0201`) · The literary analysis finds that a shift in the narrator also changes how readers assign responsibility for the same event.
- **상대의 언어를 빌려 말하다** (`vocab_c2_0036`) · Borrowing the other side's language was meant to counter the argument, but only reinforced its premise.
- **이의 절차** (`vocab_c2_0222`) · 이의 절차가 형식적으로만 존재하는지, 그 절차를 통해 실제로 결정을 바꿀 수 있는지 확인해야 합니다. / Es muss geprüft werden, ob das Widerspruchsverfahren nur auf dem Papier besteht oder tatsächlich zu einer Änderung von Entscheidungen führen kann. / We need to determine whether the appeal process exists only on paper or can actually lead to decisions being changed.
- **관점을 비틀다** (`vocab_c2_0023`) · eine Perspektive leicht verfremden / Indem das vertraute Geschehen aus der Sicht eines Kindes erzählt wird, wirkt es auf einmal ein wenig fremd.
- **플랫폼 권력** (`vocab_c2_0228`) · 추천과 수익 배분을 모두 좌우할 수 있는 플랫폼 권력은 문화 유통의 조건을 바꿉니다. / Die Macht von Plattformen, sowohl Empfehlungen als auch die Erlösverteilung zu steuern, verändert die Bedingungen für die Verbreitung von Kultur. / The power platforms wield through control over both recommendations and revenue sharing changes how culture circulates.
- **책임 소재를 가리다** (`vocab_c2_0004`) · 사고 원인 분석과 책임 소재를 가리는 일을 병행하면 조사 과정에서 관계자들이 방어적으로 대응할 수 있습니다. / Werden die Unfallursache und die Verantwortlichkeiten gleichzeitig geklärt, können die Beteiligten im Laufe der Untersuchung defensiv reagieren. / If an investigation examines the cause of an accident and determines responsibility at the same time, those involved may respond defensively.
- **이의 신청** (`vocab_c2_0237`) · Bei der Festlegung der Einspruchsfrist muss auch berücksichtigt werden, wie viel Zeit Betroffene brauchen, um den Bescheid zu verstehen. / The deadline for filing an appeal must allow for the time affected people need to understand the notice.
- **유예 기간을 두다** (`vocab_c2_0005`) · Weil einige Einrichtungen auf eine sofortige Anwendung des neuen Standards noch nicht vorbereitet waren, haben wir ihnen eine Übergangsfrist von drei Monaten eingeräumt. / Some institutions were not ready to apply the new standard immediately, so we allowed a three-month grace period.
- **서사가 맞물리다** (`vocab_c2_0022`) · In der letzten Szene greifen die beiden bislang getrennten Erzählstränge ineinander, wodurch die früheren Szenen in neuem Licht erscheinen.
- **호칭 관습** (`vocab_c2_0242`) · 기사는 직함 대신 이름으로 직원을 부르는 회사에서 호칭 관습과 실제 의사결정 구조가 일치하는지 살핀다. / Der Artikel untersucht, ob in einem Unternehmen, das Beschäftigte mit Namen statt mit Titeln anspricht, dieser Umgang auch der tatsächlichen Entscheidungsstruktur entspricht. / The article examines whether a company that addresses employees by name instead of by title is equally nonhierarchical in how it makes decisions.
- **침묵 동의** (`vocab_c2_0119`) · 회의에서 침묵 동의가 있었다고 기록하려면 참석자에게 실제로 동의했는지 먼저 확인해야 한다. / Bevor in einem Sitzungsprotokoll Schweigen als Zustimmung festgehalten wird, muss bei den Anwesenden nachgefragt werden, ob sie tatsächlich zugestimmt haben. / Before recording silence at a meeting as consent, it is necessary to check whether the participants actually agreed.
- **절차를 기록하다** (`vocab_c2_0060`) · Seit wir festgehalten haben, wie über die Kosten von Familienfeiern entschieden wird, flammen dieselben Streitigkeiten seltener auf.
- **이견을 조율하다** (`vocab_c2_0007`) · 표결에 앞서 소수 의견의 근거를 검토하고 쟁점별로 남은 이견을 조율했습니다. / zwischen unterschiedlichen Standpunkten vermitteln / Vor der Abstimmung haben wir geprüft, worauf sich die Minderheitsposition stützt, und bei den noch strittigen Punkten vermittelt. / Before the vote, we reviewed the reasons behind the minority position and worked to reconcile the remaining differences on each issue.

## 학습 키 또는 레벨 판단 대기

- `vocab_c2_0006` 합의가 결렬되다 · FLAG_LEXEME
- `vocab_c2_0015` 시점을 교차하다 · FLAG_LEXEME
- `vocab_c2_0021` 인물에 이입하다 · FLAG_LEXEME
- `vocab_c2_0044` 책임을 시스템 탓으로 돌리다 · FLAG_LEXEME
- `vocab_c2_0053` 순응 연출 · FLAG_LEXEME
- `vocab_c2_0073` 담론 전제 · FLAG_LEXEME
- `vocab_c2_0076` 수동 은폐 · FLAG_LEXEME
- `vocab_c2_0110` 전문 장벽 · FLAG_LEXEME
- `vocab_c2_0111` 불가피 수사 · FLAG_LEXEME
- `vocab_c2_0114` 권위 인용 · FLAG_LEXEME
- `vocab_c2_0118` 규범 포장 · FLAG_LEXEME
- `vocab_c2_0131` 접근 언어 · FLAG_LEXEME
- `vocab_c2_0161` 설명 가능 주장 · FLAG_LEXEME
- `vocab_c2_0165` 감시 전환 · FLAG_LEXEME
