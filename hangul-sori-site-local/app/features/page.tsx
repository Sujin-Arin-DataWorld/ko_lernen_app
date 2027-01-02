import type { Metadata } from "next";
import { LegalShell } from "../legal";
import { languageAlternates, localeFrom, sharedPage } from "../share";

type PageProps = { searchParams: Promise<{ lang?: string }> };

const icons = ["i-laut", "seal", "i-buch", "stand", "i-ton", "book", "j-wink", "w-bell", "i-haus", "hopae", "w-fish", "box0"];

const content = {
  de: {
    eyebrow: "Produktübersicht", title: "Alle Funktionen von Hangul Sori", meta: "Alle Funktionen",
    description: "Hangul, SRS-Wortschatz, Grammatik, Szenarien, Spiele und eigene Lernpakete im Überblick.",
    intro: "Das steckt in der App. Einzelne Online-Funktionen werden während der Testphase nach und nach freigeschaltet.",
    groups: [
      ["Hangul lernen", "19 Konsonanten, 21 Vokale, Batchim, animierte Strichreihenfolge, Finger-Nachzeichnen und Erkennen, Schreiben sowie Hören."],
      ["Vokabeln A1 bis C2", "1.188 Wörter in 117 kleinen Packs, koreanische Aussprache, deutsche und englische Übersetzung, Karten und SM-2-Wiederholungsplan."],
      ["Eigene Wortlisten", "Wörter selbst ergänzen, Übersetzungen erstellen lassen, Fotos anhängen, CSV-Listen importieren und als Karten oder Quiz üben."],
      ["Grammatik", "176 Muster von den Grundlagen bis C2, verständliche Erklärungen, Audio und natürliche Beispielsätze für Alltag, Studium und öffentliche Diskussionen."],
      ["Szenarien", "Dialoge, Wortschatz, Mini-Quests und Kulturhinweise für Café, Markt, Hotel, U-Bahn, Taxi, Apotheke und weitere Alltagssituationen."],
      ["책 한 컷", "Buchseite fotografieren, lokal zuschneiden und per On-Device-OCR erkennen. Auf Wunsch wird der extrahierte Text analysiert, übersetzt und als eigenes Lernpaket gespeichert."],
      ["Spiele", "Anlaut-Quiz, Hangul Wordle, 끝말잇기 Wortkette, Lückentexte, Hör- und Übersetzungsaufgaben mit unmittelbarem Feedback."],
      ["Hörmodus und Aussprache", "Szenario-Audio mit Untertiteln und Tempi, integrierte Aussprache sowie dynamische TTS-Ausgabe für unterstützte Texte."],
      ["Fortschritt und Hanok", "Streaks, Quests, Level und Belohnungen zeigen dir, wie weit du bist. Dein eigenes Hanok öffnet später, daran bauen wir noch."],
      ["Teilen, Sync und Gye", "Optionale Pack-Freigabe, Google- oder Apple-Verknüpfung für angebotene Backups sowie Lerngruppen ab 16 Jahren mit festen Reaktionen, Stickern und Moderation."],
      ["Erinnerungen und Feedback", "Optionale Lern-Erinnerungen, Push-Mitteilungen für unterstützte Community-Aktionen und freiwilliges strukturiertes Tester-Feedback."],
      ["Local-first und Kontrolle", "Lernstand und Fotos bleiben lokal maßgeblich. Analytics, Crashlytics und Benachrichtigungen sind getrennt wählbar. Konto, Backup und lokale Daten haben eigene Löschwege."],
    ],
  },
  en: {
    eyebrow: "Product overview", title: "Everything in Hangul Sori", meta: "All features",
    description: "Hangul, SRS vocabulary, grammar, scenarios, games and your own learning packs at a glance.",
    intro: "This is what the app offers. Some online features are switched on step by step during the test phase.",
    groups: [
      ["Learn Hangul", "19 consonants, 21 vowels, batchim, animated stroke order, finger tracing and recognition, writing and listening."],
      ["Vocabulary A1 to C2", "1,188 words in 117 small packs, Korean pronunciation, German and English translations, cards and an SM-2 review schedule."],
      ["Your own word lists", "Add words, have translations created, attach photos, import CSV lists and practise them as cards or a quiz."],
      ["Grammar", "176 patterns from the basics to C2, clear explanations, audio and natural example sentences for everyday life, study and public debate."],
      ["Scenarios", "Dialogues, vocabulary, mini quests and cultural notes for the café, market, hotel, subway, taxi, pharmacy and other everyday situations."],
      ["책 한 컷", "Photograph a book page, crop it on your device and recognise the text with on-device OCR. If you wish, the text is analysed, translated and saved as your own learning pack."],
      ["Games", "Initial-consonant quiz, Hangul Wordle, the word chain 끝말잇기, gap texts, listening and translation tasks with instant feedback."],
      ["Listening mode and pronunciation", "Scenario audio with subtitles and different speeds, built-in pronunciation and spoken output for supported texts."],
      ["Progress and hanok", "Streaks, quests, levels and rewards show how far you have come. Your own hanok opens later. We are still building it."],
      ["Sharing, sync and Gye", "Optional pack sharing, a Google or Apple link for the backups on offer, and learning groups from age 16 with set reactions, stickers and moderation."],
      ["Reminders and feedback", "Optional study reminders, push messages for supported community activity and voluntary structured tester feedback."],
      ["Local first, in your control", "Your progress and photos live on your device first. Analytics, Crashlytics and notifications are separate choices. Account, backup and local data each have their own way to be deleted."],
    ],
  },
  ko: {
    eyebrow: "기능 소개", title: "한글소리의 모든 기능", meta: "주요 기능",
    description: "한글, SRS 어휘, 문법, 상황 대화, 게임, 나만의 학습 팩을 한눈에 살펴보세요.",
    intro: "앱에서 할 수 있는 일들이에요. 일부 온라인 기능은 테스트 기간 동안 차례로 열려요.",
    groups: [
      ["한글 배우기", "자음 19개, 모음 21개, 받침, 움직이는 획순, 손가락으로 따라 쓰기와 글자 인식, 쓰기와 듣기까지 배워요."],
      ["A1부터 C2까지 어휘", "1,188개 단어를 117개의 작은 팩으로 나눴어요. 한국어 발음, 독일어와 영어 뜻, 카드와 SM-2 복습 일정이 있어요."],
      ["나만의 단어장", "단어를 직접 추가하고, 번역을 만들고, 사진을 붙이고, CSV 목록을 가져와서 카드나 퀴즈로 연습해요."],
      ["문법", "기초부터 C2까지 176개 문형을 쉬운 설명, 음성, 자연스러운 예문으로 배워요. 일상, 학업, 사회적 토론에 쓰이는 문장이에요."],
      ["상황 대화", "카페, 시장, 호텔, 지하철, 택시, 약국 같은 일상에서 쓰는 대화와 어휘, 작은 퀘스트, 문화 이야기가 있어요."],
      ["책 한 컷", "책 페이지를 찍어 기기에서 자르고 글자를 인식해요. 원하면 글을 분석하고 번역해서 나만의 학습 팩으로 저장해요."],
      ["게임", "초성 퀴즈, 한글 워들, 끝말잇기, 빈칸 채우기, 듣기와 번역 문제를 풀고 바로 결과를 확인해요."],
      ["듣기 모드와 발음", "자막과 속도 조절이 있는 상황 대화 음성, 기본 발음, 지원되는 글을 읽어 주는 음성이 있어요."],
      ["진도와 한옥", "연속 학습, 퀘스트, 레벨, 보상으로 얼마나 왔는지 볼 수 있어요. 나만의 한옥은 나중에 열려요. 아직 짓고 있어요."],
      ["공유, 동기화, 계", "원할 때만 학습 팩을 공유하고, Google이나 Apple 계정을 연결해 백업할 수 있어요. 만 16세부터 함께하는 학습 모임에는 정해진 반응과 스티커, 운영 관리가 있어요."],
      ["알림과 의견 보내기", "학습 알림, 지원되는 모임 활동 알림, 테스터 의견 보내기는 모두 선택이에요."],
      ["내 기기 우선, 내가 결정", "학습 기록과 사진은 내 기기를 기준으로 보관해요. Analytics, Crashlytics, 알림은 따로 고를 수 있고, 계정과 백업, 기기 데이터도 각각 지울 수 있어요."],
    ],
  },
} as const;

export async function generateMetadata({ searchParams }: PageProps): Promise<Metadata> {
  const locale = localeFrom((await searchParams).lang);
  return { ...sharedPage(locale, content[locale].meta, content[locale].description), alternates: languageAlternates("/features", locale) };
}

export default async function Features({ searchParams }: PageProps) {
  const locale = localeFrom((await searchParams).lang);
  const c = content[locale];
  return <LegalShell art="j-sing" locale={locale} langBase="/features" eyebrow={c.eyebrow} title={c.title} intro={c.intro}>
    <div className="support-grid">{c.groups.map(([name, text], index) => <article key={name}>
      <img src={`/journey/a/${icons[index]}.webp`} alt=""/><h3>{name}</h3><p>{text}</p>
    </article>)}</div>
  </LegalShell>;
}
