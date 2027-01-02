import type { Metadata } from "next";
import { LegalShell } from "../legal";
import { languageAlternates, localeFrom, sharedPage } from "../share";


type Locale = "de" | "en" | "ko";

function ExternalLink({ href, children }: { href: string; children: React.ReactNode }) {
  return <a className="text-link" href={href} target="_blank" rel="noreferrer">{children}</a>;
}

const cookieInventory = {
  de: {
    headings: ["Name", "Anbieter", "Zweck", "Kategorie", "Dauer"],
    rows: [
      ["CookieConsent", "Hangul Sori / Usercentrics", "Speichert und dokumentiert deine Datenschutzauswahl.", "Notwendig", "Bis zu 12 Monate"],
      ["_ga", "Google Analytics", "Unterscheidet Besucher für zusammengefasste Nutzungsstatistiken.", "Statistik, nur nach Einwilligung", "180 Tage"],
      ["_ga_6R9J2N1PCC", "Google Analytics", "Ordnet Seitenaufrufe und Interaktionen einer Sitzung zu.", "Statistik, nur nach Einwilligung", "180 Tage"],
    ],
  },
  en: {
    headings: ["Name", "Provider", "Purpose", "Category", "Duration"],
    rows: [
      ["CookieConsent", "Hangul Sori / Usercentrics", "Stores and documents your privacy choice.", "Necessary", "Up to 12 months"],
      ["_ga", "Google Analytics", "Distinguishes visitors for aggregated usage statistics.", "Statistics, consent only", "180 days"],
      ["_ga_6R9J2N1PCC", "Google Analytics", "Links page views and interactions to a session.", "Statistics, consent only", "180 days"],
    ],
  },
  ko: {
    headings: ["이름", "제공자", "목적", "분류", "기간"],
    rows: [
      ["CookieConsent", "Hangul Sori / Usercentrics", "개인정보 선택을 저장하고 기록합니다.", "필수", "최대 12개월"],
      ["_ga", "Google Analytics", "집계된 이용 통계를 위해 방문자를 구분합니다.", "통계, 동의 후에만", "180일"],
      ["_ga_6R9J2N1PCC", "Google Analytics", "페이지 조회와 상호작용을 세션에 연결합니다.", "통계, 동의 후에만", "180일"],
    ],
  },
} as const;

function CookieInventory({ locale }: { locale: Locale }) {
  const inventory = cookieInventory[locale];
  return <div className="cookie-inventory" role="region" aria-label="Cookie inventory" tabIndex={0}>
    <table>
      <thead><tr>{inventory.headings.map((heading) => <th key={heading} scope="col">{heading}</th>)}</tr></thead>
      <tbody>{inventory.rows.map((row) => <tr key={row[0]}>{row.map((cell) => <td key={cell}>{cell}</td>)}</tr>)}</tbody>
    </table>
  </div>;
}

function GermanPrivacy() {
  return <>
    <div className="legal-card">
      <h2>1. Verantwortliche Stelle</h2>
      <p><b>Sujin Park, Sujin Arin DataWorld</b><br />Kurfürstenstraße 14<br />60486 Frankfurt am Main<br />Deutschland<br />E-Mail: <a className="text-link" href="mailto:hello@hangul-sori.com">hello@hangul-sori.com</a></p>
      <p>Datenschutzanfragen können jederzeit per E-Mail gestellt werden. Die vollständigen Anbieterangaben stehen im <a className="text-link" href="/impressum">Impressum</a>.</p>
    </div>

    <div className="legal-card">
      <h2>2. Bereitstellung, Sicherheit und Serverprotokolle</h2>
      <p>Die Website und das Testerformular werden über Cloudflare bereitgestellt. Beim Abruf können technisch erforderliche Daten wie IP-Adresse, Datum und Uhrzeit, aufgerufene Adresse, Referrer, Browser- und Betriebssystemangaben in Sicherheits- und Zugriffsprotokollen verarbeitet werden. Zweck ist die sichere, stabile Auslieferung sowie die Abwehr von Missbrauch.</p>
      <p>Rechtsgrundlage ist Art. 6 Abs. 1 lit. f DSGVO. Unser berechtigtes Interesse liegt im sicheren Betrieb der Website. Empfänger kann Cloudflare, Inc. als Auftragsverarbeiter sein. Übermittlungen außerhalb des EWR erfolgen nach den vertraglichen Schutzmechanismen von Cloudflare. Protokolle werden nur so lange aufbewahrt, wie sie für Betrieb, Fehleranalyse und Missbrauchsabwehr erforderlich sind. Mehr dazu: <ExternalLink href="https://www.cloudflare.com/privacypolicy/">Cloudflare Privacy Policy</ExternalLink>.</p>
    </div>

    <div className="legal-card" id="cookies">
      <h2>3. Einwilligungsverwaltung mit Cookiebot</h2>
      <p>Wir verwenden Cookiebot CMP von Usercentrics A/S, Dänemark, um deine Auswahl zu technisch nicht notwendigen Cookies zu erfassen, durchzusetzen und nach Art. 7 Abs. 1 DSGVO nachweisen zu können. Dabei können Einwilligungsstatus, Zeitstempel, die aufgerufene URL, Browserdaten und eine zur Protokollierung anonymisierte IP-Adresse verarbeitet werden.</p>
      <p>Die für die Einwilligungsverwaltung erforderliche Speicherung ist nach § 25 Abs. 2 Nr. 2 TDDDG technisch notwendig. Soweit personenbezogene Daten für den Nachweis verarbeitet werden, stützen wir dies auf Art. 6 Abs. 1 lit. c DSGVO. Nicht notwendige Dienste bleiben bis zu deiner aktiven Auswahl gesperrt. Du kannst deine Auswahl jederzeit über „Cookie-Einstellungen“ im Footer widerrufen oder ändern.</p>
      <CookieInventory locale="de" />
    </div>

    <div className="legal-card" id="website-analytics">
      <h2>4. Google Analytics nur nach Einwilligung</h2>
      <p>Wir verwenden Google Analytics 4, Mess-ID G-6R9J2N1PCC, ausschließlich nach aktiver Zustimmung zur Kategorie „Statistik“. Vorher wird das Google-Analytics-Skript nicht geladen und es findet keine Anfrage an Google Analytics statt. Werbespeicher, Google Signals, Werbenutzerdaten und personalisierte Werbung sind deaktiviert.</p>
      <p>Nach Zustimmung können besuchte Seiten, Interaktionen, Zeitstempel, technische Browser- und Geräteangaben, eine ungefähre Region sowie Cookie-Kennungen verarbeitet werden. Rechtsgrundlagen sind deine Einwilligung nach Art. 6 Abs. 1 lit. a DSGVO und § 25 Abs. 1 TDDDG. Empfänger ist Google Ireland Limited; eine Verarbeitung durch Google LLC in den USA kann nicht ausgeschlossen werden. Google verwendet dafür die in seinen Datenverarbeitungsbedingungen vorgesehenen Schutzmechanismen, einschließlich Angemessenheitsbeschlüssen und Standardvertragsklauseln, soweit anwendbar.</p>
      <p>Website-Cookies von Google Analytics laufen 180 Tage nach der letzten Messung ab; bei einem weiteren Besuch nach Einwilligung beginnt diese Frist erneut. Für Ereignis- und Nutzerdaten ist in Google Analytics eine Aufbewahrungsfrist von 2 Monaten eingestellt. Google löscht abgelaufene Daten im monatlichen Verfahren; zusammengefasste Berichte können länger bestehen bleiben. Beim Widerruf wird die weitere Messung gestoppt und vorhandene Google-Analytics-Cookies dieser Website werden gelöscht. Bereits rechtmäßig verarbeitete Daten bleiben vom Widerruf unberührt. Mehr dazu: <ExternalLink href="https://policies.google.com/privacy">Google-Datenschutzerklärung</ExternalLink>.</p>
    </div>

    <div className="legal-card" id="tester-applications">
      <h2>5. Bewerbungen für den App-Test</h2>
      <p>Wenn du das Testerformular absendest, verarbeiten wir Name oder Spitzname, Einladungsadresse, Plattform, Gerät, Betriebssystem, Erklärungssprache, Koreanisch-Niveau, ausgewählte Testbereiche, Altersbestätigung, Testbereitschaft und eine freiwillige Nachricht. Pflichtangaben sind erforderlich, um die Bewerbung zu prüfen und eine passende Einladung zu senden.</p>
      <p>Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO für vorvertragliche Maßnahmen auf deine Anfrage. Das Formular wird durch einen Cloudflare Worker verarbeitet und an ein durch Google bereitgestelltes Betreiber-Postfach gesendet. Auf der Website wird keine zusätzliche Bewerberdatenbank geführt. E-Mails werden spätestens sechs Monate nach Ende der betreffenden Testphase gelöscht, sofern keine weitere Abstimmung oder gesetzliche Aufbewahrung erforderlich ist.</p>
    </div>

    <div className="legal-card">
      <h2>6. Datenschutz in der App</h2>
      <p>Lernfortschritt, SRS-Status, Spielergebnisse, Einstellungen, eigene Lernpakete, Notizen sowie Buch- oder Wortfotos bleiben grundsätzlich lokal auf deinem Gerät. Beim Start erstellt die App eine zufällige Firebase-UID und ruft Einstellungen über Firebase Remote Config ab. Die folgenden Daten werden nur verarbeitet, wenn du die jeweilige Funktion nutzt:</p>
      <ul>
        <li><b>Konto und Cloud-Backup:</b> Bei der Anmeldung mit Google, Apple oder Facebook erhalten wir die Anbieterzuordnung und, soweit der Anbieter sie übermittelt, E-Mail-Adresse und Anzeigename. Erst danach können Lernfortschritt, eigene Lernpakete und Bücherregal-Text in Firebase gesichert werden.</li>
        <li><b>Telefonnummer:</b> Wenn du deine Nummer bestätigst, verarbeitet Firebase Authentication sie für den SMS-Code und speichert sie an deinem Konto.</li>
        <li><b>Kontakte:</b> Nur nach deiner Freigabe liest die App Telefonnummern aus deinem Adressbuch, um Freunde zu finden. Übertragen werden ausschließlich Hashwerte der Nummern, keine Namen. Hashwerte von Telefonnummern sind pseudonym, nicht anonym. Wir nutzen sie nur für diesen Abgleich und speichern sie nicht. Andere können dich nur finden, wenn du das gesondert einschaltest; dafür speichern wir einen verschlüsselt abgeleiteten Suchwert deiner eigenen Nummer, bis du die Funktion ausschaltest oder dein Konto löschst.</li>
        <li><b>Mikrofon:</b> Die Aussprachebewertung startet, soweit sie angeboten wird, nur nach gesonderter Einwilligung und Mikrofonfreigabe. Eine Aufnahme von höchstens 10 Sekunden und der angezeigte Satz gehen an Microsoft Azure Speech (Region Deutschland West-Mitte). Wir speichern die Aufnahme nicht auf unseren Servern.</li>
        <li><b>Fotos und Übersetzung:</b> Bilder werden auf dem Gerät zugeschnitten und mit ML Kit erkannt und nicht hochgeladen. Forderst du eine Analyse oder Übersetzung an, werden der erkannte Text und die Zielsprache übertragen und Textteile an DeepL gesendet. Übersetzungen können auf unseren Servern zwischengespeichert werden.</li>
        <li><b>Sprachausgabe:</b> Koreanischer Text, den du anhören möchtest, kann an Google Cloud Text-to-Speech gesendet werden. Das erzeugte Audio kann auf unseren Servern und auf deinem Gerät zwischengespeichert werden.</li>
        <li><b>Gye-Lernkreise (ab 16 Jahren):</b> Wir verarbeiten UID, Spitzname, Rolle, Lernbeiträge, Reaktionen, Meldungen und Blockierungen. Andere Mitglieder sehen deinen Spitznamen und deine Beiträge.</li>
        <li><b>Teilen:</b> Geteilte Lernpakete sind für alle abrufbar, die den Code kennen, und lassen sich in der App 30 Tage lang öffnen. Ein veröffentlichtes Dancheong-Bild ist mit Text und Signatur für alle mit dem Link sichtbar, bis du es zurückziehst.</li>
        <li><b>Testfeedback:</b> Deine Bewertung, ein freiwilliger Freitext und wenige technische Angaben werden mit deiner UID gespeichert.</li>
        <li><b>Benachrichtigungen, Analytics und Crashlytics:</b> Diese Funktionen sind standardmäßig aus. Nach deiner Aktivierung werden ein Geräte-Token für Mitteilungen beziehungsweise Nutzungs- und Absturzdaten verarbeitet.</li>
      </ul>
      <p>Rechtsgrundlage für die von dir angeforderten Funktionen ist Art. 6 Abs. 1 lit. b DSGVO. Analytics, Crashlytics, Kontaktabgleich und Aussprachebewertung beruhen auf deiner Einwilligung nach Art. 6 Abs. 1 lit. a DSGVO. Die Abwehr von Missbrauch beruht auf Art. 6 Abs. 1 lit. f DSGVO.</p>
      <p>Empfänger sind Google (Firebase und Google Cloud), DeepL und Microsoft sowie bei der Anmeldung Google, Apple oder Meta. Eine Verarbeitung außerhalb des EWR kann nicht ausgeschlossen werden. Die App enthält keine Werbung, verwendet keine Werbe-ID und fragt keinen Standort ab. Kontodaten bleiben gespeichert, bis du sie oder dein Konto löschst, soweit oben keine kürzere Frist genannt ist.</p>
      <p><a className="text-link" href="/account-deletion">Konto und Daten löschen</a></p>
    </div>

    <div className="legal-card">
      <h2>7. Deine Rechte</h2>
      <p>Du hast nach Maßgabe der DSGVO das Recht auf Auskunft, Berichtigung, Löschung, Einschränkung der Verarbeitung, Datenübertragbarkeit und Widerspruch. Eine Einwilligung kannst du jederzeit mit Wirkung für die Zukunft widerrufen. Es findet keine ausschließlich automatisierte Entscheidung mit rechtlicher oder ähnlich erheblicher Wirkung statt.</p>
      <p>Schreibe an <a className="text-link" href="mailto:hello@hangul-sori.com?subject=Hangul%20Sori%20Datenschutz">hello@hangul-sori.com</a>. Du kannst dich außerdem bei einer Datenschutzaufsichtsbehörde beschweren, insbesondere beim <ExternalLink href="https://datenschutz.hessen.de/">Hessischen Beauftragten für Datenschutz und Informationsfreiheit</ExternalLink>.</p>
    </div>
  </>;
}

function EnglishPrivacy() {
  return <>
    <div className="legal-card">
      <h2>1. Controller</h2>
      <p><b>Sujin Park, Sujin Arin DataWorld</b><br />Kurfürstenstraße 14<br />60486 Frankfurt am Main<br />Germany<br />Email: <a className="text-link" href="mailto:hello@hangul-sori.com">hello@hangul-sori.com</a></p>
      <p>You may contact us about privacy at any time. Full provider details are available in the <a className="text-link" href="/impressum">legal notice</a>.</p>
    </div>

    <div className="legal-card">
      <h2>2. Delivery, security, and server logs</h2>
      <p>The website and tester form are delivered through Cloudflare. Requests may process technically required information such as IP address, time, requested URL, referrer, browser, and operating system in access and security logs. We use this information to deliver the site reliably and prevent abuse.</p>
      <p>The legal basis is Article 6(1)(f) GDPR. Our legitimate interest is the secure operation of the website. Cloudflare, Inc. may receive the data as our processor. Transfers outside the EEA use Cloudflare&apos;s contractual safeguards. Logs are kept only as long as necessary for operation, troubleshooting, and abuse prevention. See the <ExternalLink href="https://www.cloudflare.com/privacypolicy/">Cloudflare Privacy Policy</ExternalLink>.</p>
    </div>

    <div className="legal-card" id="cookies">
      <h2>3. Consent management with Cookiebot</h2>
      <p>We use Cookiebot CMP from Usercentrics A/S, Denmark, to record and enforce your choices about non-essential cookies and to demonstrate consent under Article 7(1) GDPR. It may process consent status, timestamp, visited URL, browser information, and an anonymized IP address for the consent log.</p>
      <p>Storage needed to remember and enforce your choice is strictly necessary under section 25(2)(2) TDDDG. Processing needed to demonstrate consent is based on Article 6(1)(c) GDPR. Optional services remain blocked until you actively choose them. You can withdraw or change your choice at any time through “Cookie settings” in the footer.</p>
      <CookieInventory locale="en" />
    </div>

    <div className="legal-card" id="website-analytics">
      <h2>4. Google Analytics only after consent</h2>
      <p>We use Google Analytics 4, measurement ID G-6R9J2N1PCC, only after you actively accept the Statistics category. Before that, the Google Analytics script is not downloaded and no Google Analytics request is made. Advertising storage, Google Signals, advertising user data, and personalized advertising are disabled.</p>
      <p>After consent, visited pages, interactions, timestamps, browser and device information, an approximate region, and cookie identifiers may be processed. The legal bases are your consent under Article 6(1)(a) GDPR and section 25(1) TDDDG. The recipient is Google Ireland Limited; processing by Google LLC in the United States cannot be ruled out. Google uses the safeguards in its data processing terms, including adequacy decisions and standard contractual clauses where applicable.</p>
      <p>Google Analytics cookies on this website expire 180 days after the last measurement; another visit after consent restarts that period. The configured retention period for event and user data in Google Analytics is 2 months. Google deletes expired data in its monthly processing; aggregated reports may remain longer. If you withdraw consent, further measurement stops and existing Google Analytics cookies for this website are removed. Withdrawal does not affect processing that was lawful before it. See <ExternalLink href="https://policies.google.com/privacy">Google&apos;s Privacy Policy</ExternalLink>.</p>
    </div>

    <div className="legal-card" id="tester-applications">
      <h2>5. Applications for the app test</h2>
      <p>When you submit the tester form, we process your name or nickname, invitation email, platform, device, operating system, explanation language, Korean level, selected test areas, age confirmation, testing commitment, and an optional message. Required fields are needed to review your application and send the correct invitation.</p>
      <p>The legal basis is Article 6(1)(b) GDPR for steps taken at your request before participation. A Cloudflare Worker processes the form and sends it to the operator&apos;s mailbox, which is provided by Google. The website does not keep a separate applicant database. Emails are deleted no later than six months after the relevant test phase ends unless continued coordination or a legal retention duty requires them.</p>
    </div>

    <div className="legal-card">
      <h2>6. Privacy in the app</h2>
      <p>Learning progress, SRS state, game results, settings, your own learning packs, notes, and book or word photos normally stay on your device. At startup the app creates a random Firebase UID and fetches settings through Firebase Remote Config. The following data is processed only when you use the feature concerned:</p>
      <ul>
        <li><b>Account and cloud backup:</b> When you sign in with Google, Apple, or Facebook, we receive the provider association and, where the provider supplies them, your email address and display name. Only then can learning progress, your own packs, and bookshelf text be backed up to Firebase.</li>
        <li><b>Phone number:</b> If you verify your number, Firebase Authentication processes it to send the SMS code and stores it with your account.</li>
        <li><b>Contacts:</b> Only after you allow access does the app read phone numbers from your address book to find friends. It sends hashes of the numbers and never names. Hashed phone numbers are pseudonymous, not anonymous. We use them only for that match and do not store them. Others can find you only if you turn this on separately; we then store a keyed lookup value derived from your own number until you turn it off or delete your account.</li>
        <li><b>Microphone:</b> Where pronunciation assessment is offered, it starts only after separate consent and microphone permission. A recording of up to 10 seconds and the displayed phrase are sent to Microsoft Azure Speech (Germany West Central region). We do not store the recording on our servers.</li>
        <li><b>Photos and translation:</b> Images are cropped and recognized on the device with ML Kit and are not uploaded. If you request analysis or translation, the recognized text and target language are transmitted and text segments are sent to DeepL. Translations may be cached on our servers.</li>
        <li><b>Speech playback:</b> Korean text you ask to hear may be sent to Google Cloud Text-to-Speech. The generated audio may be cached on our servers and on your device.</li>
        <li><b>Gye learning circles (16 and older):</b> We process UID, nickname, role, learning contributions, reactions, reports, and blocks. Other members see your nickname and contributions.</li>
        <li><b>Sharing:</b> A shared learning pack can be opened by anyone who knows its code, and the app opens it for 30 days. A published Dancheong artwork, including its text and signature, is visible to anyone with the link until you revoke it.</li>
        <li><b>Tester feedback:</b> Your rating, optional free text, and limited technical context are stored with your UID.</li>
        <li><b>Notifications, Analytics, and Crashlytics:</b> These are off by default. Once you turn them on, a device token for messages, or usage and crash data, is processed.</li>
      </ul>
      <p>The legal basis for features you request is Article 6(1)(b) GDPR. Analytics, Crashlytics, contact matching, and pronunciation assessment are based on your consent under Article 6(1)(a) GDPR. Abuse prevention is based on Article 6(1)(f) GDPR.</p>
      <p>Recipients are Google (Firebase and Google Cloud), DeepL, and Microsoft, and for sign-in Google, Apple, or Meta. Processing outside the EEA cannot be ruled out. The app has no advertising, does not use an advertising ID, and does not request your location. Account data is kept until you delete it or your account unless a shorter period is stated above.</p>
      <p><a className="text-link" href="/account-deletion?lang=en">Delete account and data</a></p>
    </div>

    <div className="legal-card">
      <h2>7. Your rights</h2>
      <p>Subject to the GDPR, you have rights of access, correction, deletion, restriction, data portability, and objection. You may withdraw consent at any time for the future. We do not make decisions based solely on automated processing that have legal or similarly significant effects.</p>
      <p>Contact <a className="text-link" href="mailto:hello@hangul-sori.com?subject=Hangul%20Sori%20Privacy">hello@hangul-sori.com</a>. You may also complain to a data protection authority, in particular the <ExternalLink href="https://datenschutz.hessen.de/">Hessian Commissioner for Data Protection and Freedom of Information</ExternalLink>.</p>
    </div>
  </>;
}

function KoreanPrivacy() {
  return <>
    <div className="legal-card">
      <h2>1. 개인정보처리자</h2>
      <p><b>Sujin Park, Sujin Arin DataWorld</b><br />Kurfürstenstraße 14<br />60486 Frankfurt am Main<br />독일<br />이메일: <a className="text-link" href="mailto:hello@hangul-sori.com">hello@hangul-sori.com</a></p>
      <p>개인정보 문의는 언제든 이메일로 접수할 수 있습니다. 전체 사업자 정보는 <a className="text-link" href="/impressum">법적 고지</a>에서 확인할 수 있습니다.</p>
    </div>

    <div className="legal-card">
      <h2>2. 웹사이트 제공과 보안 기록</h2>
      <p>웹사이트와 테스터 신청 폼은 Cloudflare를 통해 제공됩니다. 접속 과정에서 IP 주소, 접속 시각, 요청 주소, 리퍼러, 브라우저와 운영체제 정보가 보안 및 접속 기록으로 처리될 수 있습니다. 목적은 안정적인 서비스 제공과 오용 방지이며, 근거는 GDPR 제6조 제1항 f호의 정당한 이익입니다.</p>
      <p>Cloudflare, Inc.가 처리자로 참여할 수 있으며 EEA 외 전송에는 Cloudflare의 계약상 보호조치가 적용됩니다. 기록은 운영, 오류 분석, 오용 방지에 필요한 기간만 보관합니다. <ExternalLink href="https://www.cloudflare.com/privacypolicy/">Cloudflare 개인정보처리방침</ExternalLink></p>
    </div>

    <div className="legal-card" id="cookies">
      <h2>3. Cookiebot 동의 관리</h2>
      <p>비필수 쿠키에 대한 선택을 기록하고 적용하기 위해 덴마크 Usercentrics A/S의 Cookiebot CMP를 사용합니다. 동의 상태, 시각, 방문 URL, 브라우저 정보와 동의 기록용 익명화 IP 주소가 처리될 수 있습니다.</p>
      <p>선택을 기억하고 적용하기 위한 저장은 TDDDG 제25조 제2항 제2호에 따라 기술적으로 필요합니다. 선택하지 않은 서비스는 차단됩니다. 푸터의 ‘쿠키 설정’에서 언제든 동의를 철회하거나 변경할 수 있습니다.</p>
      <CookieInventory locale="ko" />
    </div>

    <div className="legal-card" id="website-analytics">
      <h2>4. 동의 후에만 사용하는 Google Analytics</h2>
      <p>측정 ID G-6R9J2N1PCC의 Google Analytics 4는 사용자가 ‘통계’에 동의한 뒤에만 사용합니다. 그 전에는 Google Analytics 스크립트와 네트워크 요청이 모두 차단됩니다. 광고 저장, Google Signals, 광고용 사용자 데이터와 개인 맞춤 광고는 비활성화합니다.</p>
      <p>동의 후 방문 페이지, 상호작용, 시각, 브라우저와 기기 정보, 대략적인 지역, 쿠키 식별자가 처리될 수 있습니다. 법적 근거는 GDPR 제6조 제1항 a호 및 TDDDG 제25조 제1항의 동의입니다. 수신자는 Google Ireland Limited이며 미국의 Google LLC가 처리할 가능성이 있습니다. 해당 전송에는 적용 가능한 적정성 결정과 표준계약조항 등 Google의 보호조치가 사용됩니다.</p>
      <p>이 웹사이트의 Google Analytics 쿠키는 마지막 측정 후 180일이 지나면 만료되며, 동의 상태에서 다시 방문하면 이 기간이 새로 시작됩니다. Google Analytics의 이벤트 및 사용자 데이터 보관 설정은 2개월입니다. 기간이 지난 데이터는 Google의 월별 처리 과정에서 삭제되며 집계 보고서는 더 오래 남을 수 있습니다. 동의를 철회하면 추가 측정이 중단되고 이 사이트의 Google Analytics 쿠키를 삭제합니다. <ExternalLink href="https://policies.google.com/privacy">Google 개인정보처리방침</ExternalLink></p>
    </div>

    <div className="legal-card" id="tester-applications">
      <h2>5. 앱 테스터 신청</h2>
      <p>테스터 신청 시 이름 또는 별명, 초대 이메일, 플랫폼, 기기, 운영체제, 설명 언어, 한국어 수준, 테스트 분야, 나이 확인, 테스트 참여 가능 여부와 선택 메시지를 처리합니다. 필수 정보는 신청 검토와 정확한 초대 전송에 필요합니다.</p>
      <p>법적 근거는 참여 요청에 따른 사전 조치를 위한 GDPR 제6조 제1항 b호입니다. 신청은 Cloudflare Worker를 거쳐 Google이 제공하는 운영자 메일함으로 전달됩니다. 웹사이트에는 별도 신청자 데이터베이스를 두지 않습니다. 메일은 해당 테스트 단계 종료 후 최대 6개월 이내 삭제합니다. 추가 협의나 법정 보관 의무가 있는 경우는 제외합니다.</p>
    </div>

    <div className="legal-card">
      <h2>6. 앱 안의 데이터</h2>
      <p>학습 진도, SRS 상태, 게임 결과, 설정, 개인 학습팩, 메모, 책·단어 사진은 원칙적으로 기기에 저장됩니다. 앱을 시작하면 임의의 Firebase UID를 만들고 Firebase Remote Config에서 설정을 불러옵니다. 아래 데이터는 해당 기능을 사용할 때만 처리합니다.</p>
      <ul>
        <li><b>계정과 클라우드 백업:</b> Google, Apple 또는 Facebook으로 로그인하면 제공자 연결 정보와 제공자가 전달한 이메일 주소, 표시 이름을 받습니다. 로그인한 뒤에만 학습 진도, 개인 학습팩, 책장 텍스트를 Firebase에 백업할 수 있습니다.</li>
        <li><b>전화번호:</b> 번호를 인증하면 Firebase Authentication이 SMS 코드 발송에 사용하고 계정에 저장합니다.</li>
        <li><b>연락처:</b> 사용자가 허용한 경우에만 친구를 찾기 위해 주소록의 전화번호를 읽습니다. 번호의 해시값만 전송하고 이름은 전송하지 않습니다. 전화번호 해시값은 익명 정보가 아니라 가명 정보입니다. 이 비교에만 사용하고 저장하지 않습니다. 다른 사용자가 나를 찾을 수 있게 하려면 별도로 켜야 하며, 이때 내 번호에서 비밀 키로 만든 검색값을 기능을 끄거나 계정을 삭제할 때까지 저장합니다.</li>
        <li><b>마이크:</b> 발음 평가가 제공되는 경우 별도 동의와 마이크 권한을 받은 뒤에만 시작합니다. 최대 10초 녹음과 화면의 문장을 Microsoft Azure Speech(독일 서중부 리전)로 전송합니다. 녹음은 당사 서버에 저장하지 않습니다.</li>
        <li><b>사진과 번역:</b> 이미지는 기기에서 자르고 ML Kit으로 인식하며 업로드하지 않습니다. 분석이나 번역을 요청하면 인식된 텍스트와 대상 언어를 전송하고 텍스트 일부를 DeepL로 보냅니다. 번역 결과는 서버에 캐시될 수 있습니다.</li>
        <li><b>음성 재생:</b> 듣기를 요청한 한국어 텍스트는 Google Cloud Text-to-Speech로 전송될 수 있습니다. 생성된 음성은 서버와 기기에 캐시될 수 있습니다.</li>
        <li><b>Gye 학습 모임(만 16세 이상):</b> UID, 닉네임, 역할, 학습 기여, 반응, 신고와 차단 정보를 처리합니다. 다른 구성원은 닉네임과 기여를 볼 수 있습니다.</li>
        <li><b>공유:</b> 공유한 학습팩은 코드를 아는 사람이 앱에서 30일 동안 열 수 있습니다. 공개한 단청 작품은 글과 서명을 포함해 철회할 때까지 링크를 가진 누구나 볼 수 있습니다.</li>
        <li><b>테스터 피드백:</b> 평가, 선택 입력한 글, 최소한의 기술 정보를 UID와 함께 저장합니다.</li>
        <li><b>알림, Analytics, Crashlytics:</b> 기본적으로 꺼져 있습니다. 켜면 알림용 기기 토큰 또는 이용·오류 데이터를 처리합니다.</li>
      </ul>
      <p>사용자가 요청한 기능의 법적 근거는 GDPR 제6조 제1항 b호입니다. Analytics, Crashlytics, 연락처 비교와 발음 평가는 제6조 제1항 a호의 동의에 근거합니다. 오용 방지는 제6조 제1항 f호에 근거합니다.</p>
      <p>수신자는 Google(Firebase 및 Google Cloud), DeepL, Microsoft이며 로그인 시에는 Google, Apple 또는 Meta입니다. EEA 밖에서 처리될 가능성을 배제할 수 없습니다. 앱에는 광고가 없고 광고 ID를 사용하지 않으며 위치를 요청하지 않습니다. 위에 더 짧은 기간이 없는 계정 데이터는 사용자가 데이터나 계정을 삭제할 때까지 보관합니다.</p>
      <p><a className="text-link" href="/account-deletion?lang=ko">계정 및 데이터 삭제</a></p>
    </div>

    <div className="legal-card">
      <h2>7. 사용자의 권리</h2>
      <p>GDPR에 따라 열람, 정정, 삭제, 처리 제한, 데이터 이동 및 반대 권리를 행사할 수 있습니다. 동의는 언제든 장래에 대해 철회할 수 있습니다. 법적 또는 유사하게 중대한 영향을 주는 완전 자동화 의사결정은 하지 않습니다.</p>
      <p><a className="text-link" href="mailto:hello@hangul-sori.com?subject=Hangul%20Sori%20Privacy">hello@hangul-sori.com</a>으로 연락하거나 <ExternalLink href="https://datenschutz.hessen.de/">헤센주 개인정보보호 감독기관</ExternalLink>에 민원을 제기할 수 있습니다.</p>
    </div>
  </>;
}

const heading = {
  de: { eyebrow: "Stand: 1. Januar 2027", title: "Datenschutz", intro: "Hier erklären wir, welche Daten die Website, das Testerformular und die Hangul Sori App verarbeiten, warum das geschieht und welche Rechte du hast." },
  en: { eyebrow: "Updated 1 January 2027", title: "Privacy", intro: "This notice explains what the website, tester form, and Hangul Sori app process, why we do so, and the rights available to you." },
  ko: { eyebrow: "2027년 1월 1일 기준", title: "개인정보처리방침", intro: "웹사이트, 테스터 신청 폼과 Hangul Sori 앱에서 어떤 데이터를 왜 처리하는지, 사용자가 어떤 권리를 갖는지 설명합니다." },
} as const;

const description = {
  de: "Datenschutzhinweise für die Hangul Sori Website, Testbewerbungen und App.",
  en: "Privacy information for the Hangul Sori website, test applications and app.",
  ko: "Hangul Sori 웹사이트, 테스터 신청과 앱의 개인정보 안내입니다.",
} as const;

export async function generateMetadata({ searchParams }: { searchParams: Promise<{ lang?: string }> }): Promise<Metadata> {
  const locale = localeFrom((await searchParams).lang);
  return { ...sharedPage(locale, heading[locale].title, description[locale]), alternates: languageAlternates("/privacy", locale) };
}

export default async function Privacy({ searchParams }: { searchParams: Promise<{ lang?: string }> }) {
  const { lang } = await searchParams;
  const locale: Locale = lang === "en" ? "en" : lang === "ko" ? "ko" : "de";
  const c = heading[locale];
  return <LegalShell art="t-proud" locale={locale} langBase="/privacy" eyebrow={c.eyebrow} title={c.title} intro={c.intro}>
    {locale === "en" ? <EnglishPrivacy /> : locale === "ko" ? <KoreanPrivacy /> : <GermanPrivacy />}
  </LegalShell>;
}
